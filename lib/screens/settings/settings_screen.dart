import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _dobController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadDob();
  }

  Future<void> _loadDob() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    final data = doc.data();
    if (data != null && data['dob'] != null) {
      _dobController.text = data['dob'];
    }
  }

  Future<void> _saveDob() async {
    setState(() => _saving = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      'dob': _dobController.text.trim(),
    });

    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved')),
    );
  }

  Future<void> _changeEmail() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Use FirebaseAuth.updateEmail() here if needed.')),
    );
  }

  Future<void> _changePassword() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Use FirebaseAuth.updatePassword() here if needed.')),
    );
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF9F5BFF);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ListView(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.settings,
              color: purple,
              size: 70,
            ),

            const SizedBox(height: 30),

            TextField(
              controller: _dobController,
              decoration: const InputDecoration(
                labelText: 'Date of Birth (optional)',
                hintText: 'MM/DD/YYYY',
              ),
            ),

            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _saveDob,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Personal Info'),
              ),
            ),

            const SizedBox(height: 30),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.email_outlined, color: purple),
              title: const Text('Change Email'),
              onTap: _changeEmail,
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline, color: purple),
              title: const Text('Change Password'),
              onTap: _changePassword,
            ),

            const Divider(),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
