import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/services/ledger_service.dart';

class AdminBillerLedgerScreen extends StatelessWidget {
  final String billerId;
  final String billerName;
  final String billerEmail;

  const AdminBillerLedgerScreen({
    super.key,
    required this.billerId,
    required this.billerName,
    required this.billerEmail,
  });

  @override
  Widget build(BuildContext context) {
    final adminId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text('Biller Account'),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: LedgerService().ledgerStream(
          adminId: adminId,
          billerId: billerId,
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'Ledger not found for this biller.',
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final ledger = snapshot.data!.docs.first.data();
          final int balance = ledger['balance'] as int;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _card(
                  title: 'Biller',
                  content: '$billerName\n$billerEmail',
                ),
                const SizedBox(height: 12),

                _card(
                  title: 'Ledger Summary',
                  content:
                  'Total Bills: ${ledger['totalBills']}\n'
                      'Total Paid: ${ledger['totalPaid']}\n'
                      '${balance >= 0 ? 'Remaining' : 'Advance'}: ${balance.abs()}',
                ),

                const SizedBox(height: 20),

                // ================= ADMIN BILL HISTORY =================
                Expanded(
                  child: _billHistory(adminId, billerId),
                ),

                const SizedBox(height: 16),

                // ================= PAY SECTION =================
                _payBox(context, adminId),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================= ADMIN BILL HISTORY =================
  Widget _billHistory(String adminId, String billerId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('bills')
          .where('adminId', isEqualTo: adminId)
          .where('billerId', isEqualTo: billerId)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No bills yet.'));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bill History',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            Expanded(
              child: ListView(
                children: snapshot.data!.docs.map((doc) {
                  final bill = doc.data();
                  return Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(bill['title'] ?? 'Untitled Bill'),
                      subtitle: Text(
                        'Date: ${bill['createdAt']?.toDate().toString().split(' ')[0]}',
                      ),
                      trailing: Text(
                        'Rs ${bill['totalAmount']}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= PAY BOX =================
  Widget _payBox(BuildContext context, String adminId) {
    final TextEditingController ctrl = TextEditingController();

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pay Combined Amount',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                ),
                onPressed: () async {
                  if (ctrl.text.trim().isEmpty) return;

                  final int payAmount = int.parse(ctrl.text.trim());

                  await LedgerService().payCombined(
                    adminId: adminId,
                    billerId: billerId,
                    payAmount: payAmount,
                  );

                  if (!context.mounted) return;
                  Navigator.pop(context);
                },
                child: const Text(
                  'Pay',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= CARD UI =================
  Widget _card({required String title, required String content}) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }
}
