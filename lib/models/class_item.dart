class ClassItem {
  final String id;
  final String course;
  final String day;
  final String time;
  final String room;

  ClassItem({
    required this.id,
    required this.course,
    required this.day,
    required this.time,
    required this.room,
  });

  // بنخزّن الـ Map مباشرة في Hive من غير الحاجة لـ code generation
  Map<String, String> toMap() => {
        'id': id,
        'course': course,
        'day': day,
        'time': time,
        'room': room,
      };

  factory ClassItem.fromMap(Map data) => ClassItem(
        id: data['id'].toString(),
        course: data['course'].toString(),
        day: data['day'].toString(),
        time: data['time'].toString(),
        room: data['room'].toString(),
      );
}