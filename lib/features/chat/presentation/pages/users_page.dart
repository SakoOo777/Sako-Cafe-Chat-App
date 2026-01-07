import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'chat_page.dart';
import '../../../auth/domain/entities/user_profile_entity.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String myUid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('مشاركو سكو كافيه'),
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // جلب جميع المستخدمين ما عدا المستخدم الحالي لتجنب مراسلة النفس
        stream: FirebaseFirestore.instance
            .collection('users')
            .where('uid', isNotEqualTo: myUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ ما في تحميل المستخدمين'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final usersDocs = snapshot.data?.docs ?? [];

          if (usersDocs.isEmpty) {
            return const Center(
              child: Text('لا يوجد مستخدمون آخرون مسجلون حالياً'),
            );
          }

          return ListView.builder(
            itemCount: usersDocs.length,
            itemBuilder: (context, index) {
              final userData = usersDocs[index].data() as Map<String, dynamic>;
              final user = UserProfileEntity.fromMap(userData);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  // --- التعديل هنا: إضافة الـ Stack لإظهار حالة الاتصال ---
                  leading: Stack(
                    children: [
                      CircleAvatar(
                        backgroundImage:
                            (user.photoUrl != null && user.photoUrl!.isNotEmpty)
                                ? NetworkImage(user.photoUrl!)
                                : null,
                        child: (user.photoUrl == null || user.photoUrl!.isEmpty)
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      // إذا كان المستخدم متصلاً، نظهر النقطة الخضراء
                      if (user.isOnline)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  title: Text(user.displayName),
                  subtitle: Text(user.publicKey != null
                      ? "🛡️ تشفير مفعل"
                      : "⚠️ لم يفعل التشفير بعد"),
                  trailing: const Icon(Icons.chat_bubble_outline,
                      color: Color(0xFF4E342E)),
                  onTap: () {
                    if (user.publicKey == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'هذا المستخدم لم يقم بتوليد مفاتيح الأمان بعد')),
                      );
                      return;
                    }

                    // توليد معرف محادثة فريد بين الشخصين (ترتيب الـ UIDs أبجدياً)
                    final List<String> ids = [myUid, user.uid];
                    ids.sort();
                    final String chatId = ids.join('_');

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatPage(
                          chatId: chatId,
                          receiverId: user.uid,
                          receiverName: user.displayName,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
