import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/class_item.dart';
import '../services/schedule_service.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const _days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  Future<void> _showEditor(BuildContext context, [ClassItem? existing]) {
    final service = ScheduleService();
    final courseCtrl = TextEditingController(text: existing?.course ?? '');
    final timeCtrl = TextEditingController(text: existing?.time ?? '');
    final roomCtrl = TextEditingController(text: existing?.room ?? '');
    String day = existing?.day ?? _days.first;

    return showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? 'New class' : 'Edit class'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: courseCtrl,
                  decoration: const InputDecoration(labelText: 'Course name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: day,
                  decoration: const InputDecoration(labelText: 'Day'),
                  items: _days
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (v) => setLocal(() => day = v ?? day),
                ),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Time (e.g. 10:00 - 11:30)',
                  ),
                ),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(labelText: 'Room'),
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
                if (courseCtrl.text.trim().isEmpty) return;
                final item = ClassItem(
                  id: existing?.id ??
                      DateTime.now().microsecondsSinceEpoch.toString(),
                  course: courseCtrl.text.trim(),
                  day: day,
                  time: timeCtrl.text.trim(),
                  room: roomCtrl.text.trim(),
                );
                await service.save(item);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = ScheduleService();
    return Scaffold(
      body: ValueListenableBuilder(
        valueListenable: service.box.listenable(),
        builder: (context, _, __) {
          final items = service.getAll();
          if (items.isEmpty) {
            return const Center(child: Text('No classes yet. Tap + to add.'));
          }
          // ترتيب حسب اليوم ثم الوقت
          items.sort((a, b) {
            final d = _days.indexOf(a.day).compareTo(_days.indexOf(b.day));
            return d != 0 ? d : a.time.compareTo(b.time);
          });
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return Card(
                child: ListTile(
                  title: Text(c.course),
                  subtitle: Text('${c.day} | ${c.time}\nRoom: ${c.room}'),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Edit',
                        onPressed: () => _showEditor(context, c),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        tooltip: 'Delete',
                        onPressed: () => service.delete(c.id),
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
        tooltip: 'Add class',
        child: const Icon(Icons.add),
      ),
    );
  }
}