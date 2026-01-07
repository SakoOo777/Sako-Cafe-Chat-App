import 'package:flutter/material.dart';
import '../../domain/repositories/i_chat_repository.dart';
import '../../../../injection_container.dart';
import 'chat_page.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SearchUserPage extends StatefulWidget {
  const SearchUserPage({super.key});

  @override
  State<SearchUserPage> createState() => _SearchUserPageState();
}

class _SearchUserPageState extends State<SearchUserPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  void _searchUser() async {
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();

    final result = await sl<IChatRepository>().searchUserByEmail(email);

    result.fold(
      (error) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error)));
      },
      (user) {
        setState(() => _isLoading = false);
        final String myUid = FirebaseAuth.instance.currentUser!.uid;
        // توليد ChatId
        final chatId = myUid.hashCode <= user['uid'].hashCode
            ? "${myUid}_${user['uid']}"
            : "${user['uid']}_$myUid";

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatPage(
              chatId: chatId,
              receiverId: user['uid'],
              receiverName: user['name'] ?? 'مستخدم سكو',
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text("بحث عن صديق"),
          backgroundColor: const Color(0xFF4E342E)),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                hintText: "أدخل البريد الإلكتروني لصديقك",
                prefixIcon: const Icon(Icons.search),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _searchUser,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4E342E)),
                    child: const Text("ابدأ المحادثة",
                        style: TextStyle(color: Colors.white)),
                  ),
          ],
        ),
      ),
    );
  }
}
