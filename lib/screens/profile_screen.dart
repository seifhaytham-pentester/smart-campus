import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _uid = FirebaseAuth.instance.currentUser!.uid;
  final _nameCtrl = TextEditingController();
  final _photoCtrl = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String _email = '';
  String _photoUrl = '';
  String? _message;

  DocumentReference<Map<String, dynamic>> get _doc =>
      FirebaseFirestore.instance.collection('users').doc(_uid);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final snap = await _doc.get();
      final data = snap.data() ?? {};
      _nameCtrl.text = data['name'] ?? '';
      _photoCtrl.text = data['photoUrl'] ?? '';
      _email = data['email'] ?? '';
      _photoUrl = data['photoUrl'] ?? '';
    } catch (_) {
      _message = 'Could not load profile.';
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _message = 'Name cannot be empty.');
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await _doc.update({
        'name': _nameCtrl.text.trim(),
        'photoUrl': _photoCtrl.text.trim(),
      });
      _photoUrl = _photoCtrl.text.trim();
      _message = 'Profile saved.';
    } catch (_) {
      _message = 'Could not save. Check your connection.';
    }
    if (!mounted) return;
    setState(() => _saving = false);
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _photoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final initials = Text(
      _initials(_nameCtrl.text),
      style: const TextStyle(fontSize: 36),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: CircleAvatar(
              radius: 56,
              backgroundImage:
                  _photoUrl.isNotEmpty ? NetworkImage(_photoUrl) : null,
              // لو الصورة فشلت في التحميل، بنرجع للحروف الأولى
              onBackgroundImageError:
                  _photoUrl.isNotEmpty ? (_, __) => setState(() => _photoUrl = '') : null,
              child: _photoUrl.isEmpty ? initials : null,
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(_email)),
          const SizedBox(height: 24),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _photoCtrl,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'Photo URL',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          if (_message != null) Text(_message!),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => AuthService().logout(),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}