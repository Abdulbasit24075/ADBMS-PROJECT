import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth/signup_screen.dart';
import '../core/services/relationship_service.dart';
import 'create_bill_screen.dart';
import 'biller_ledger_screen.dart';
import 'biller_bills_history_screen.dart';

class BillerDashboard extends StatelessWidget {
  const BillerDashboard({super.key});

  Future<Map<String, dynamic>> _getBillerAndAdminData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final firestore = FirebaseFirestore.instance;

    final billerDoc = await firestore.collection('users').doc(uid).get();
    final adminData = await RelationshipService().getAdminForBiller();

    return {
      'biller': billerDoc.data(),
      'admin': adminData,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Biller Dashboard'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SignupScreen()),
                    (route) => false,
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Map<String, dynamic>>(
          future: _getBillerAndAdminData(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final biller = snapshot.data!['biller'];
            final admin = snapshot.data!['admin'];

            return Column(
              children: [

                // ================= BILLER CARD =================
                _infoCard(
                  title: 'Biller Details',
                  color: Colors.deepPurple,
                  textColor: Colors.white,
                  children: [
                    Text('Name: ${biller['name']}'),
                    Text('Email: ${biller['email']}'),
                    const Text('Role: Biller'),
                  ],
                ),

                const SizedBox(height: 16),

                // ================= ADMIN CARD =================
                _infoCard(
                  title: 'My Admin',
                  color: Colors.deepPurple.shade50,
                  textColor: Colors.black,
                  children: admin != null
                      ? [
                    Text('Name: ${admin['name']}'),
                    Text('Email: ${admin['email']}'),
                  ]
                      : [const Text('No admin assigned')],
                ),

                const SizedBox(height: 24),

                // ================= ACTION BUTTONS =================
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1,
                    children: [

                      _actionCard(
                        icon: Icons.add_circle_outline,
                        label: 'Create Bill',
                        color: Colors.deepPurple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CreateBillScreen(),
                            ),
                          );
                        },
                      ),

                      _actionCard(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'My Bills',
                        color: Colors.indigo,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BillerLedgerScreen(),
                            ),
                          );
                        },
                      ),

                      // ✅ NEW BUTTON ADDED HERE
                      _actionCard(
                        icon: Icons.message_outlined,
                        label: 'Bills / Messages',
                        color: Colors.teal,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                              const BillerBillsHistoryScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ================= REUSABLE INFO CARD =================
  Widget _infoCard({
    required String title,
    required Color color,
    required Color textColor,
    required List<Widget> children,
  }) {
    return Card(
      color: color,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 12),
            ...children.map(
                  (e) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: DefaultTextStyle(
                  style: TextStyle(color: textColor),
                  child: e,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= REUSABLE ACTION CARD =================
  Widget _actionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Card(
        color: color,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.white),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
