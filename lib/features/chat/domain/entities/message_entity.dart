import 'package:equatable/equatable.dart';
import 'package:hive/hive.dart';

// هذا السطر ضروري جداً لتوليد الملف g.dart
part 'message_entity.g.dart';

@HiveType(typeId: 0) // رقم تعريف فريد للموديل في Hive
class MessageEntity extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final Map<String, String> keys;

  @HiveField(5)
  final bool isRead;

  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.keys,
    this.isRead = false,
  });

  @override
  List<Object?> get props => [id, senderId, content, timestamp, keys, isRead];
}
