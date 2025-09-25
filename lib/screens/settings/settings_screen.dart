import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _auth = FirebaseAuth.instance;

  bool _darkMode = false;
  bool _notifEnabled = true;
  String _language = 'ไทย';

  // --- controllers สำหรับแก้ไขโปรไฟล์ ---
  final _nameCtl = TextEditingController();
  final _photoCtl = TextEditingController();
  bool _savingProfile = false;

  @override
  void dispose() {
    _nameCtl.dispose();
    _photoCtl.dispose();
    super.dispose();
  }

  // ---------- Profile Edit Sheet ----------
  Future<void> _openEditProfileSheet() async {
    final u = _auth.currentUser;
    _nameCtl.text = u?.displayName ?? '';
    _photoCtl.text = u?.photoURL ?? '';

    await showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            top: 8,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> save() async {
                final user = _auth.currentUser;
                if (user == null) return;
                setModalState(() => _savingProfile = true);
                try {
                  final newName = _nameCtl.text.trim();
                  final newPhoto = _photoCtl.text.trim();
                  if (newName != (user.displayName ?? '')) {
                    await user.updateDisplayName(newName);
                  }
                  if (newPhoto != (user.photoURL ?? '')) {
                    await user.updatePhotoURL(newPhoto);
                  }
                  await user.reload();
                  if (!mounted) return;
                  Navigator.pop(context); // ปิดแผ่นล่าง
                  setState(() {}); // refresh การ์ดด้านบน
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('บันทึกโปรไฟล์เรียบร้อย')),
                  );
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('บันทึกไม่สำเร็จ: $e')),
                  );
                } finally {
                  if (mounted) setModalState(() => _savingProfile = false);
                }
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Edit profile',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                      hintText: 'https://...',
                      prefixIcon: Icon(Icons.link_outlined),
                    ),
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: _savingProfile
                        ? const Center(
                            child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: CircularProgressIndicator(),
                          ))
                        : ElevatedButton.icon(
                            onPressed: save,
                            icon: const Icon(Icons.save_outlined),
                            label: const Text('Save'),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // ---------- Language picker ----------
  void _pickLanguage() async {
    final lang = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Language',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _LangTile(
                value: 'ไทย',
                selected: _language == 'ไทย',
                onTap: () => Navigator.pop(context, 'ไทย'),
              ),
              _LangTile(
                value: 'English',
                selected: _language == 'English',
                onTap: () => Navigator.pop(context, 'English'),
              ),
            ],
          ),
        ),
      ),
    );
    if (lang != null && mounted) {
      setState(() => _language = lang);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('เปลี่ยนภาษาเป็น $_language')));
    }
  }

  void _aboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Star Wars Shop',
      applicationVersion: 'v1.0.0',
      applicationIcon: const Icon(Icons.shopping_bag),
      children: const [
        SizedBox(height: 8),
        Text(
            'แอปตัวอย่างสำหรับขายสินค้า Star Wars\nFlutter + Firebase demo project.'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // ===== User summary card + ปุ่มแก้ไขในตัว =====
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: (user?.photoURL ?? '').isNotEmpty
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: (user?.photoURL ?? '').isEmpty
                        ? const Icon(Icons.person, size: 28)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          (user?.displayName?.isNotEmpty ?? false)
                              ? user!.displayName!
                              : 'Guest',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(user?.email ?? '-',
                            style:
                                TextStyle(color: Theme.of(context).hintColor)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit profile',
                    onPressed: _openEditProfileSheet,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // ===== General =====
          _SectionHeader('ทั่วไป'),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: const Text('Edit profile'),
                  subtitle: const Text('แก้ไขชื่อและรูปโปรไฟล์'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openEditProfileSheet,
                ),
                const Divider(height: 0),
                SwitchListTile(
                  value: _darkMode,
                  onChanged: (v) {
                    setState(() => _darkMode = v);
                    // TODO: เชื่อมกับ ThemeProvider ถ้าต้องการเปลี่ยนธีมทั้งแอป
                  },
                  title: const Text('Dark mode'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.translate_outlined),
                  title: const Text('Language'),
                  subtitle: Text(_language),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _pickLanguage,
                ),
                const Divider(height: 0),
                SwitchListTile(
                  value: _notifEnabled,
                  onChanged: (v) => setState(() => _notifEnabled = v),
                  title: const Text('Notifications'),
                  subtitle:
                      const Text('รับการแจ้งเตือนโปรโมชั่นและสถานะออเดอร์'),
                  secondary: const Icon(Icons.notifications_active_outlined),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ===== Shopping =====
          _SectionHeader('การสั่งซื้อ'),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Order history'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, '/orders'),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('ที่อยู่จัดส่ง'),
                  subtitle: const Text('เพิ่ม/แก้ไขที่อยู่ของคุณ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _comingSoon(context, 'ที่อยู่จัดส่ง'),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.credit_card_outlined),
                  title: const Text('วิธีชำระเงิน'),
                  subtitle: const Text('ผูกบัตร/แก้ไขวิธีชำระเงิน'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _comingSoon(context, 'วิธีชำระเงิน'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // ===== Support =====
          _SectionHeader('ช่วยเหลือ'),
          Card(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.help_outline),
                  title: const Text('Help Center'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _comingSoon(context, 'Help Center'),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Terms & Privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _comingSoon(context, 'Terms & Privacy'),
                ),
                const Divider(height: 0),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('About app'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _aboutDialog,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ===== Sign out =====
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () async {
                await AuthService().signOut();
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                    context, '/signin', (_) => false);
              },
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
            ),
          ),
        ],
      ),
    );
  }

  void _comingSoon(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: const Text('ฟีเจอร์นี้กำลังจะมาเร็ว ๆ นี้'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('ตกลง')),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary.withOpacity(.8),
          letterSpacing: .3,
        ),
      ),
    );
  }
}

class _LangTile extends StatelessWidget {
  final String value;
  final bool selected;
  final VoidCallback onTap;
  const _LangTile(
      {required this.value, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading:
          Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off),
      title: Text(value),
    );
  }
}
