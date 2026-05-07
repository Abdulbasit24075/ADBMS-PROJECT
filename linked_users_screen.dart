import 'package:flutter/material.dart';
import '../core/services/relationship_service.dart';
import 'admin_biller_ledger_screen.dart';
class LinkedUsersScreen extends StatelessWidget {
  const LinkedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = RelationshipService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Billers'),
        backgroundColor: Colors.deepPurple,
      ),
      body: FutureBuilder(
        future: service.getLinkedUsersForAdmin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data as List<Map<String, dynamic>>;

          if (users.isEmpty) {
            return const Center(child: Text('No users added yet'));
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (_, i) {
              return ListTile(
                leading: const Icon(Icons.person),
                title: Text(users[i]['name']),
                subtitle: Text(users[i]['email']),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AdminBillerLedgerScreen(
                        billerId: users[i]['uid'],
                        billerName: users[i]['name'],
                        billerEmail: users[i]['email'],
                      ),
                    ),
                  );
                },
              );

            },
          );
        },
      ),
    );
  }
}
