import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/chat_contact_entity.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../../../injection_container.dart';
import 'chat_page.dart';
import 'search_user_page.dart'; // 👈 تأكد من استيراد صفحة البحث

class ChatListPage extends StatelessWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context) {
    // التحقق من وجود مستخدم مسجل لتجنب الخطأ
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("يرجى تسجيل الدخول")),
      );
    }
    final String myUid = user.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("محادثات سكو كافيه"),
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
      ),
      // 🚨 تم نقل الزر إلى هنا داخل الـ Scaffold
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4E342E),
        child: const Icon(Icons.add_comment, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SearchUserPage()),
          );
        },
      ),
      body: StreamBuilder<List<ChatContactEntity>>(
        stream: sl<IChatRepository>().getChatContacts(myUid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("حدث خطأ: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("لا توجد محادثات بعد"));
          }

          final contacts = snapshot.data!;
          return ListView.separated(
            itemCount: contacts.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFD7CCC8),
                  child: Icon(Icons.person, color: Color(0xFF4E342E)),
                ),
                title: Text(contact.contactName,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(contact.lastMessage,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(DateFormat('hh:mm a').format(contact.timestamp),
                        style: const TextStyle(fontSize: 12)),
                    if (contact.unreadCount > 0)
                      Container(
                        margin: const EdgeInsets.only(top: 4),
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                            color: Color(0xFF4E342E), shape: BoxShape.circle),
                        child: Text("${contact.unreadCount}",
                            style: const TextStyle(
                                color: Colors.white, fontSize: 10)),
                      ),
                  ],
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        chatId: _generateChatId(myUid, contact.contactId),
                        receiverId: contact.contactId,
                        receiverName: contact.contactName,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _generateChatId(String uid1, String uid2) {
    return uid1.hashCode <= uid2.hashCode ? "${uid1}_$uid2" : "${uid2}_$uid1";
  }
}
