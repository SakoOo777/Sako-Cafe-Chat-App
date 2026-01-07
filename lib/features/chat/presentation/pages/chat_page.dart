import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../bloc/chat_bloc.dart';
import '../../domain/entities/message_entity.dart';
// استيراد الواجهة ضروري جداً لكي يتعرف عليها GetIt
import '../../domain/repositories/i_chat_repository.dart';
import '../../../../injection_container.dart';
import '../../../../core/security/encryption_service.dart';

class ChatPage extends StatefulWidget {
  final String chatId;
  final String receiverId;
  final String receiverName;

  const ChatPage({
    super.key,
    required this.chatId,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final EncryptionService _encryptionService = sl<EncryptionService>();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final String? _myUid = FirebaseAuth.instance.currentUser?.uid;

  String? _myPrivateKey;
  late Box<MessageEntity> _chatBox;

  @override
  void initState() {
    super.initState();
    _chatBox = Hive.box<MessageEntity>('decrypted_messages');
    _loadPrivateKey();
    context.read<ChatBloc>().add(LoadMessagesEvent(widget.chatId));
    _markAsRead();
  }

  void _markAsRead() {
    if (_myUid != null) {
      // الحل الجذري للخطأ: استدعاء الواجهة المسجلة في injection_container
      sl<IChatRepository>().markMessagesAsRead(widget.chatId, _myUid!);
    }
  }

  Future<void> _loadPrivateKey() async {
    final key = await _secureStorage.read(key: 'private_key_$_myUid');
    if (mounted) {
      setState(() {
        _myPrivateKey = key;
      });
    }
  }

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;
    context.read<ChatBloc>().add(SendMessageEvent(
          chatId: widget.chatId,
          receiverId: widget.receiverId,
          messageText: _messageController.text.trim(),
        ));
    _messageController.clear();
  }

// ... الاستيرادات كما هي ...

  String _processMessageContent(MessageEntity message) {
    // 1. التحقق من Hive
    if (_chatBox.containsKey(message.id)) {
      final cached = _chatBox.get(message.id)!;
      if (!cached.content.startsWith("[") && cached.content != "...") {
        return cached.content;
      }
    }

    // 2. التحقق من المفتاح الخاص
    if (_myPrivateKey == null || _myUid == null) return "...";

    try {
      // 3. جلب المفتاح المشفر الخاص بي من الخريطة
      final myEncryptedKey = message.keys[_myUid];

      if (myEncryptedKey == null) return "رسالة مشفرة";

      // 4. فك تشفير مفتاح الجلسة (AES Key)
      final aesKey = _encryptionService.decryptAESKeyWithRSA(
          myEncryptedKey, _myPrivateKey!);

      // 5. فك تشفير المحتوى
      final decryptedText =
          _encryptionService.decryptMessageAES(message.content, aesKey);

      // 6. التخزين في Hive لعدم تكرار العملية
      final decryptedMessage = MessageEntity(
        id: message.id,
        senderId: message.senderId,
        content: decryptedText,
        timestamp: message.timestamp,
        keys: message.keys,
        isRead: message.isRead,
      );
      _chatBox.put(message.id, decryptedMessage);

      return decryptedText;
    } catch (e) {
      debugPrint("Decryption Error: $e");
      return "[خطأ في فك التشفير]";
    }
  }

// ... باقي كلاس ChatPage كما هو ...

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(widget.receiverName),
        backgroundColor: const Color(0xFF4E342E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) {
                if (state is ChatLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ChatMessagesLoaded) {
                  final messages = state.messages;
                  if (messages.isEmpty) {
                    return const Center(child: Text("ابدأ المحادثة الآن.."));
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final bool isMe = msg.senderId == _myUid;
                      final String timeString =
                          DateFormat('hh:mm a').format(msg.timestamp);

                      return Align(
                        alignment:
                            isMe ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 12),
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          decoration: BoxDecoration(
                            color:
                                isMe ? const Color(0xFF4E342E) : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(isMe ? 18 : 0),
                              bottomRight: Radius.circular(isMe ? 0 : 18),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _processMessageContent(msg),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: isMe ? Colors.white : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    timeString,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: isMe
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                  if (isMe) ...[
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.done_all,
                                      size: 14,
                                      color: msg.isRead
                                          ? Colors.blueAccent
                                          : Colors.white60,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                } else if (state is ChatError) {
                  return Center(child: Text(state.message));
                }
                return const SizedBox();
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "اكتب رسالة آمنة...",
                  fillColor: const Color(0xFFF5F5F5),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              backgroundColor: const Color(0xFF4E342E),
              child: IconButton(
                onPressed: _sendMessage,
                icon: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
