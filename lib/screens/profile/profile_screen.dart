import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = FirebaseAuth.instance;

  final _nameCtl = TextEditingController();
  final _photoCtl = TextEditingController();
  bool _saving = false;

  User? get _user => _auth.currentUser;

  @override
  void initState() {
    super.initState();
    final u = _user;
    _nameCtl.text = u?.displayName ?? '';
    _photoCtl.text = u?.photoURL ?? '';
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _photoCtl.dispose();
    super.dispose();
  }

  // ===== Actions =====
  Future<void> _saveProfile() async {
    final u = _user;
    if (u == null) return;
    setState(() => _saving = true);
    try {
      final name = _nameCtl.text.trim();
      final photo = _photoCtl.text.trim();
      if (name != (u.displayName ?? '')) await u.updateDisplayName(name);
      if (photo != (u.photoURL ?? '')) await u.updatePhotoURL(photo);
      await u.reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('อัปเดตโปรไฟล์เรียบร้อย')),
      );
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('บันทึกไม่สำเร็จ: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _user?.email;
    if (email == null || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ไม่พบอีเมลของผู้ใช้')),
      );
      return;
    }
    try {
      await _auth.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ $email แล้ว')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ส่งลิงก์ไม่สำเร็จ: $e')),
      );
    }
  }

  void _openEditSheet() {
    _nameCtl.text = _user?.displayName ?? '';
    _photoCtl.text = _user?.photoURL ?? '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 8,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Edit profile',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtl,
              decoration: const InputDecoration(
                labelText: 'Display name',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _photoCtl,
              decoration: const InputDecoration(
                labelText: 'Photo URL',
                hintText: 'https://…',
                prefixIcon: Icon(Icons.link_outlined),
              ),
              keyboardType: TextInputType.url,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: _saving
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _saveProfile();
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== UI =====
  @override
  Widget build(BuildContext context) {
    final u = _user;
    if (u == null) {
      return const Scaffold(body: Center(child: Text('ยังไม่ได้เข้าสู่ระบบ')));
    }

    final gradient = const LinearGradient(
      colors: [Color(0xFFF7F9FF), Color(0xFFFFFFFF)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    'Profile',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),

                  // Avatar + edit button
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundImage: (u.photoURL ?? '').isNotEmpty
                            ? NetworkImage(u.photoURL!)
                            : null,
                        child: (u.photoURL ?? '').isEmpty
                            ? const Icon(Icons.person, size: 56)
                            : null,
                      ),
                      Positioned(
                        right: MediaQuery.of(context).size.width > 720
                            ? 720 / 2 - 56
                            : MediaQuery.of(context).size.width / 2 - 56,
                        bottom: 2,
                        child: Material(
                          color: Theme.of(context).colorScheme.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _openEditSheet,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(Icons.edit,
                                  color: Colors.white, size: 18),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Name + Email
                  Text(
                    (u.displayName?.isNotEmpty ?? false)
                        ? u.displayName!
                        : 'Guest',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(u.email ?? '-',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 18),

                  // Stats row (ปรับให้เข้ากับ e-commerce)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: const [
                      _StatItem(
                        icon: Icons.receipt_long_outlined,
                        value: '12',
                        label: 'Orders',
                      ),
                      _StatItem(
                        icon: Icons.favorite_outline,
                        value: '8',
                        label: 'Wishlist',
                      ),
                      _StatItem(
                        icon: Icons.payments_outlined,
                        value: '\$720',
                        label: 'Spent',
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Menu card
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.05),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        _MenuTile(
                          icon: Icons.person_outline,
                          title: 'Personal',
                          onTap: _openEditSheet, // แก้ชื่อ/รูป
                        ),
                        const Divider(height: 0),
                        _MenuTile(
                          icon: Icons.tune_outlined,
                          title: 'General',
                          onTap: () =>
                              Navigator.pushNamed(context, '/settings'),
                        ),
                        const Divider(height: 0),
                        _MenuTile(
                          icon: Icons.notifications_none_outlined,
                          title: 'Notification',
                          onTap: () =>
                              Navigator.pushNamed(context, '/settings'),
                        ),
                        const Divider(height: 0),
                        _MenuTile(
                          icon: Icons.help_outline,
                          title: 'Help',
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => const AlertDialog(
                              title: Text('Help'),
                              content: Text('ฟีเจอร์นี้กำลังจะมาเร็ว ๆ นี้'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Bottom actions
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: u.uid));
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('คัดลอก UID แล้ว')),
                            );
                          },
                          icon: const Icon(Icons.key_outlined),
                          label: const Text('Copy UID'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _resetPassword,
                          icon: const Icon(Icons.lock_reset_outlined),
                          label: const Text('Reset password'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===== Small widgets =====

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final hint = Theme.of(context).hintColor;
    return Column(
      children: [
        Icon(icon, size: 22),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: hint, fontSize: 12)),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      minLeadingWidth: 0,
      dense: true,
    );
  }
}
