import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.store, super.key});
  final dynamic store;

  static const Color _primary = Color(0xFF137C72);
  static const Color _background = Color(0xFFF8FAF9);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // App header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: _primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.medication_rounded,
                    color: _primary,
                    size: 36,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'MediSync',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Your personal medication companion',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 26),

          _sectionTitle('APP INFORMATION'),

          const SizedBox(height: 12),

          _infoCard(
            icon: Icons.notifications_active_outlined,
            title: 'Local Reminders',
            subtitle:
                'Medication reminders are scheduled locally on your device.',
            badge: 'Local',
          ),

          _infoCard(
            icon: Icons.storage_rounded,
            title: 'Local Data Storage',
            subtitle: 'Your medication information is stored on this device.',
          ),

          _infoCard(
            icon: Icons.wifi_off_rounded,
            title: 'Offline Functionality',
            subtitle: 'Manage your medications without an account or cloud connection.',
          ),

          const SizedBox(height: 26),

          _sectionTitle('MORE INFORMATION'),

          const SizedBox(height: 12),

          _menuCard(
            icon: Icons.info_outline_rounded,
            title: 'About MediSync',
            subtitle: 'Learn more about the application',
            onTap: () => _showInfoDialog(
              context,
              title: 'About MediSync',
              description:
                  'MediSync is a personal medication reminder application '
                  'designed to help you organize your medication schedules '
                  'and stay on track with your daily routine.\n\n'
                  'Manage your medications, track their status, and receive '
                  'locally scheduled reminders directly on your device.',
            ),
          ),

          _menuCard(
            icon: Icons.code_rounded,
            title: 'Developer Information',
            subtitle: 'Application development and credits',
            onTap: () => _showInfoDialog(
              context,
              title: 'Developer Information',
              description:
                  'MediSync is developed using Flutter and Dart.\n\n'
                  'Developer: Prem Kumar Rajbhar\n'
                  'Platform: Android\n\n'
                  'Built with a focus on simplicity, usability, '
                  'and personal medication management.',
            ),
          ),

          _menuCard(
            icon: Icons.smartphone_rounded,
            title: 'App Version',
            subtitle: 'Version 1.0.0',
            showArrow: false,
          ),

          const SizedBox(height: 30),

          // Footer
          Column(
            children: [
              const Icon(Icons.favorite_rounded, color: _primary, size: 18),
              const SizedBox(height: 8),
              const Text(
                'Made with care for better medication management.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 5),
              Text(
                'MediSync © 2026',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
            ],
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Section heading
  static Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: Color(0xFF52647A),
        letterSpacing: 0.8,
      ),
    );
  }

  // Information card
  static Widget _infoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _iconContainer(icon),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: _primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  color: _primary,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Navigation-style information card
  static Widget _menuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    bool showArrow = true,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        leading: _iconContainer(icon),
        title: Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        trailing: showArrow
            ? const Icon(Icons.chevron_right_rounded, color: Colors.grey)
            : null,
      ),
    );
  }

  // Icon background
  static Widget _iconContainer(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: _primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: _primary, size: 21),
    );
  }

  // Information dialog
  static void _showInfoDialog(
    BuildContext context, {
    required String title,
    required String description,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        content: Text(
          description,
          style: const TextStyle(
            fontSize: 13,
            height: 1.6,
            color: Colors.black87,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: _primary, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
