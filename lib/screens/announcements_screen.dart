import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class Announcement {
  final String id;
  final String title;
  final String body;
  final int timestamp;

  Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  factory Announcement.fromMap(String id, Map data) {
    return Announcement(
      id: id,
      title: (data['title'] ?? '').toString(),
      body: (data['body'] ?? '').toString(),
      timestamp: (data['timestamp'] ?? 0) as int,
    );
  }
}

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  // الرابط بتاع الـ Realtime Database بتاعك
  static final DatabaseReference _ref = FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL:
        'https://smart-campus-4d47c-default-rtdb.europe-west1.firebasedatabase.app',
  ).ref('announcements');

  Future<void> _showEditor(BuildContext context, [Announcement? existing]) {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    return showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'New announcement' : 'Edit announcement'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: bodyCtrl,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Body'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              final data = {
                'title': titleCtrl.text.trim(),
                'body': bodyCtrl.text.trim(),
                'timestamp': ServerValue.timestamp,
              };
              if (existing == null) {
                await _ref.push().set(data);
              } else {
                await _ref.child(existing.id).update(data);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  String _date(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<DatabaseEvent>(
        stream: _ref.onValue,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load announcements.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final value = snapshot.data!.snapshot.value;
          if (value == null || value is! Map) {
            return const Center(child: Text('No announcements yet.'));
          }
          final items = value.entries
              .map((e) => Announcement.fromMap(e.key.toString(), e.value as Map))
              .toList()
            ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final a = items[i];
              return Card(
                child: ListTile(
                  title: Text(a.title),
                  subtitle: Text('${a.body}\n${_date(a.timestamp)}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Edit',
                        onPressed: () => _showEditor(context, a),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Delete',
                        onPressed: () => _ref.child(a.id).remove(),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditor(context),
        tooltip: 'Add announcement',
        child: const Icon(Icons.add),
      ),
    );
  }
}