import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/security/encryption_service.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/chat_contact_entity.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements IChatRepository {
  final FirebaseFirestore _firestore;
  final EncryptionService _encryptionService;

  ChatRepositoryImpl(this._firestore, this._encryptionService);

  @override
  Future<Either<String, Map<String, dynamic>>> searchUserByEmail(
      String email) async {
    try {
      final result = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .get();

      if (result.docs.isEmpty) return const Left("المستخدم غير موجود");

      final userData = result.docs.first.data();
      userData['uid'] = result.docs.first.id;
      return Right(userData);
    } catch (e) {
      return Left("خطأ في البحث: $e");
    }
  }

  @override
  Stream<List<MessageEntity>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => MessageModel.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  @override
  Future<void> markMessagesAsRead(String chatId, String userId) async {
    try {
      // 1. تحديث الرسائل لتصبح "مقروءة" في مجموعة الرسائل
      final snapshot = await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .where('senderId', isNotEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (var doc in snapshot.docs) {
          batch.update(doc.reference, {'isRead': true});
        }
        await batch.commit();
      }

      // 2. تحديد الطرف الآخر (المستلم) لتصفير العداد في قائمة المحادثات
      // تم إصلاح الأقواس غير الضرورية هنا (Linter Fix)
      final otherUserId =
          chatId.replaceFirst("${userId}_", "").replaceFirst("_$userId", "");

      final chatRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('chats')
          .doc(otherUserId);

      final docSnapshot = await chatRef.get();
      if (docSnapshot.exists) {
        await chatRef.update({'unreadCount': 0});
      }
    } catch (e) {
      debugPrint("Error marking messages as read: $e");
    }
  }

  @override
  Stream<List<ChatContactEntity>> getChatContacts(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('chats')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ChatContactEntity(
          contactId: doc.id,
          contactName: data['contactName'] ?? 'مستخدم سكو',
          lastMessage: data['lastMessage'] ?? '',
          timestamp: data['timestamp'] != null
              ? (data['timestamp'] as Timestamp).toDate()
              : DateTime.now(),
          unreadCount: data['unreadCount'] ?? 0,
        );
      }).toList();
    });
  }

  @override
  Future<Either<String, Unit>> sendMessage({
    required String chatId,
    required String receiverId,
    required String messageText,
  }) async {
    try {
      final myUid = FirebaseAuth.instance.currentUser?.uid;
      if (myUid == null) return const Left("يجب تسجيل الدخول أولاً");

      final myDoc = await _firestore.collection('users').doc(myUid).get();
      final receiverDoc =
          await _firestore.collection('users').doc(receiverId).get();

      if (!receiverDoc.exists) return const Left("تعذر العثور على المستلم");

      final myPublicKey = myDoc.data()?['publicKey'];
      final receiverPublicKey = receiverDoc.data()?['publicKey'];

      final myName = myDoc.data()?['name'] ?? 'مستخدم';
      final receiverName = receiverDoc.data()?['name'] ?? 'صديق سكو';

      if (myPublicKey == null || receiverPublicKey == null) {
        return const Left("تأكد من تفعيل التشفير لكلا الطرفين");
      }

      final aesKey = _encryptionService.generateRandomAESKey();
      final encryptedContent =
          _encryptionService.encryptMessageAES(messageText, aesKey);
      final encryptedKeyForMe =
          _encryptionService.encryptAESKeyWithRSA(aesKey, myPublicKey);
      final encryptedKeyForReceiver =
          _encryptionService.encryptAESKeyWithRSA(aesKey, receiverPublicKey);

      final messageMap = {
        'senderId': myUid,
        'content': encryptedContent,
        'timestamp': FieldValue.serverTimestamp(),
        'keys': {
          myUid: encryptedKeyForMe,
          receiverId: encryptedKeyForReceiver,
        },
        'isRead': false,
      };

      await _firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .add(messageMap);

      await _updateChatList(
          myUid, receiverId, messageText, myName, receiverName);

      return const Right(unit);
    } catch (e) {
      return Left("فشل إرسال الرسالة: ${e.toString()}");
    }
  }

  Future<void> _updateChatList(String myUid, String receiverId,
      String lastMessage, String myName, String receiverName) async {
    final batch = _firestore.batch();

    final myChatRef = _firestore
        .collection('users')
        .doc(myUid)
        .collection('chats')
        .doc(receiverId);
    batch.set(
        myChatRef,
        {
          'contactName': receiverName,
          'lastMessage': lastMessage,
          'timestamp': FieldValue.serverTimestamp(),
          'unreadCount': 0,
        },
        SetOptions(merge: true));

    final receiverChatRef = _firestore
        .collection('users')
        .doc(receiverId)
        .collection('chats')
        .doc(myUid);
    batch.set(
        receiverChatRef,
        {
          'contactName': myName,
          'lastMessage': lastMessage,
          'timestamp': FieldValue.serverTimestamp(),
          'unreadCount': FieldValue.increment(1),
        },
        SetOptions(merge: true));

    await batch.commit();
  }

  @override
  Future<Either<String, Unit>> markAsRead(String messageId) async =>
      const Right(unit);
}
