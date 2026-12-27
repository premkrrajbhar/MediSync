import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/services/local_notification_service.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/medication/medicines_screen.dart';
import 'features/prescription/upload_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/medication/services/medication_store.dart';

void main() {
  runApp(const MediSyncApp());
}

class MediSyncApp extends StatefulWidget {
  const MediSyncApp({super.key});

  @override
  State<MediSyncApp> createState() => _MediSyncAppState();
}

class _MediSyncAppState extends State<MediSyncApp> {
  late final MedicationStore _store;
  late final LocalNotificationService _notifications;
  late final Future<void> _load;

  @override
  void initState() {
    super.initState();
    _notifications = LocalNotificationService();
    _store = MedicationStore(notifications: _notifications);
    _load = _initialize();
  }

  Future<void> _initialize() async {
    await Future.wait([_store.load(), _notifications.initialize()]);
    await _notifications.refreshSchedules(_store.medicines);
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediSync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: FutureBuilder<void>(
        future: _load,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return AppShell(store: _store);
        },
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({required this.store, super.key});

  final MedicationStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(store: widget.store),
      MedicinesScreen(store: widget.store),
      UploadScreen(store: widget.store),
      ProfileScreen(store: widget.store),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: screens),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication_rounded),
            label: 'Medicines',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_a_photo_outlined),
            selectedIcon: Icon(Icons.add_a_photo_rounded),
            label: 'Add',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
