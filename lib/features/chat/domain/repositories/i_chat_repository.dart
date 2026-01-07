import 'package:dartz/dartz.dart';
import '../entities/message_entity.dart';
import '../entities/chat_contact_entity.dart';

abstract class IChatRepository {
  // جلب الرسائل
  Stream<List<MessageEntity>> getMessages(String chatId);

  // إرسال رسالة
  Future<Either<String, Unit>> sendMessage({
    required String chatId,
    required String receiverId,
    required String messageText,
  });

  // تحديث حالة رسالة واحدة (اختياري)
  Future<Either<String, Unit>> markAsRead(String messageId);

  // تحديث حالة كل الرسائل في المحادثة (هذا ما يحتاجه ملف chat_page.dart)
  // تم تغييرها لتعود بـ Future<void> لتكون متوافقة مع العمليات غير المتزامنة
  Future<void> markMessagesAsRead(String chatId, String userId);
// أضف هذا السطر داخل كلاس IChatRepository
  Stream<List<ChatContactEntity>> getChatContacts(String userId);
// دالة للبحث عن مستخدم بواسطة البريد الإلكتروني
  Future<Either<String, Map<String, dynamic>>> searchUserByEmail(String email);
}
