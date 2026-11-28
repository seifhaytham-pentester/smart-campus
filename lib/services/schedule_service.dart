import 'package:hive_flutter/hive_flutter.dart';
import '../models/class_item.dart';

class ScheduleService {
  static const String boxName = 'schedule';

  // بتتندا مرة واحدة في main.dart قبل runApp
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(boxName);
  }

  Box get _box => Hive.box(boxName);

  // Listenable بيخلي الشاشة تتحدّث لوحدها لما الجدول يتغيّر
  Box get box => _box;

  List<ClassItem> getAll() {
    return _box.values
        .map((e) => ClassItem.fromMap(Map.from(e as Map)))
        .toList();
  }

  Future<void> save(ClassItem item) => _box.put(item.id, item.toMap());

  Future<void> delete(String id) => _box.delete(id);
}