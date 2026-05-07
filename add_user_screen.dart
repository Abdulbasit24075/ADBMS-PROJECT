import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/services/ledger_service.dart';

class AddUserScreen extends StatefulWidget {
  final String roleToAdd; // admin or biller

  const AddUserScreen({super.key, required this.roleToAdd});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final _emailController = TextEditingController();
  bool isLoading = false;

  Future<void> addUser() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    setState(() => isLoading = true);

    try {
      // find user by email
      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        throw Exception('User not found');
      }

      final linkedUserId = userQuery.docs.first.id;
      final adminId = FirebaseAuth.instance.currentUser!.uid;

      // ================= CREATE RELATIONSHIP =================
      await FirebaseFirestore.instance.collection('relationships').add({
        'createdBy': adminId,
        'linkedUserId': linkedUserId,
        'linkedUserRole': widget.roleToAdd,
        'createdAt': Timestamp.now(),
      });

      // ================= AUTO-CREATE LEDGER =================
      await LedgerService().createLedger(
        adminId: adminId,
        billerId: linkedUserId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.roleToAdd} added successfully'),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add ${widget.roleToAdd}'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'User Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: addUser,
              child: const Text('Add User'),
            ),
          ],
        ),
      ),
    );
  }
}
