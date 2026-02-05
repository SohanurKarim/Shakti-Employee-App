import 'package:hive/hive.dart';

part 'notification_model.g.dart'; // run build_runner after saving this

@HiveType(typeId: 1)
class NotificationModel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String body;

  @HiveField(2)
  String? path;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  bool isRead;

  NotificationModel({
    required this.title,
    required this.body,
    this.path,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();
}
