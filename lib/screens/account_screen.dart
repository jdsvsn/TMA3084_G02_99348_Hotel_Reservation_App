import 'package:flutter/material.dart';

import '../models/room.dart';
import '../services/app_scope.dart';

/// Signed-in user, their reservations from Firestore, and sign out.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final user = scope.auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('My Account')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(user?.email ?? 'Guest', key: const Key('userEmail')),
            subtitle: const Text('Signed in with Firebase Authentication'),
          ),
          const Divider(),
          const Text(
            'My reservations',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          if (user != null)
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: scope.hotels.watchMyReservations(user.uid),
              builder: (context, snap) {
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('No reservations yet.'),
                  );
                }
                return Column(
                  children: [
                    for (final r in items)
                      ListTile(
                        leading: const Icon(Icons.event_available),
                        title: Text('${r['roomName']}'),
                        subtitle: Text(
                          '${r['nights']} night(s), ${r['guests']} guest(s)',
                        ),
                        trailing: Text(
                          Room.formatRM((r['total'] as num).toDouble()),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            key: const Key('signOutButton'),
            onPressed: () => scope.auth.signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
