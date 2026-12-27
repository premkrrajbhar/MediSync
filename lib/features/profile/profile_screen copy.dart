import 'package:flutter/material.dart';

import '../medication/services/medication_store.dart';
import '../../shared/widgets/section_heading.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.store, super.key});

  final MedicationStore store;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Profile',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.primary,
                  child: const Icon(Icons.person_rounded, size: 30),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alex Morgan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Local demo profile',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF687781),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.edit_outlined, color: colors.primary),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading(title: 'Preferences'),
        const SizedBox(height: 10),
        _ReminderSettingsCard(store: store),
        const _SettingTile(
          icon: Icons.accessibility_new_rounded,
          title: 'Accessibility',
          subtitle: 'Text and display options',
        ),
        const _SettingTile(
          icon: Icons.lock_outline_rounded,
          title: 'Privacy and data',
          subtitle: 'Manage your information',
        ),
        const SizedBox(height: 24),
        const SectionHeading(title: 'About MediSync'),
        const SizedBox(height: 10),
        const _SettingTile(
          icon: Icons.info_outline_rounded,
          title: 'About',
          subtitle: 'Version 1.0.0 · Demo',
        ),
        const SizedBox(height: 12),
        Text(
          'MediSync helps organize medication information from your prescriptions. It does not provide medical advice.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _ReminderSettingsCard extends StatefulWidget {
  const _ReminderSettingsCard({required this.store});

  final MedicationStore store;

  @override
  State<_ReminderSettingsCard> createState() => _ReminderSettingsCardState();
}

class _ReminderSettingsCardState extends State<_ReminderSettingsCard> {
  late Future<bool> _status;
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    _status = widget.store.remindersEnabled();
  }

  Future<void> _enable() async {
    setState(() => _requesting = true);
    final enabled = await widget.store.enableReminders();
    if (!mounted) return;
    setState(() {
      _requesting = false;
      _status = Future.value(enabled);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled
              ? 'Local medication reminders are enabled.'
              : 'Reminder permissions were not granted.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<bool>(
          future: _status,
          builder: (context, snapshot) {
            final enabled = snapshot.data == true;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Local reminders',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            enabled
                                ? 'Enabled on this device'
                                : 'Permission needed on this device',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: _requesting ? null : _enable,
                    child: _requesting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            enabled ? 'Refresh reminders' : 'Enable reminders',
                          ),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Reminders use the times you entered and are stored on this device. Android may ask for notification and exact-alarm access.',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {},
    );
  }
}
