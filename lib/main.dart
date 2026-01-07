import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

// استيراد ملفات المشروع
import 'package:sako_cafe/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:sako_cafe/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:sako_cafe/features/auth/presentation/pages/login_page.dart';
import 'package:sako_cafe/features/chat/presentation/pages/chat_list_page.dart'; // ✅ تم التعديل هنا
import 'package:sako_cafe/features/chat/domain/entities/message_entity.dart';
import 'package:sako_cafe/features/auth/data/repositories/user_profile_repository_impl.dart';
import 'package:sako_cafe/injection_container.dart' as di;

import 'firebase_options.dart';

// معالجة GoogleSignIn للويب
final GoogleSignIn googleSignIn = kIsWeb
    ? GoogleSignIn(
        clientId:
            "YOUR_CLIENT_ID.apps.googleusercontent.com") // للويب يفضل تمرير clientId
    : GoogleSignIn(scopes: ['email', 'profile']);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  // تأكد من تشغيل build_runner إذا لم يكن الملف موجوداً
  Hive.registerAdapter(MessageEntityAdapter());
  await Hive.openBox<MessageEntity>('decrypted_messages');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await di.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _updateStatus(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _updateStatus(true);
    } else {
      _updateStatus(false);
    }
  }

  void _updateStatus(bool isOnline) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      di.sl<UserProfileRepositoryImpl>().updateUserPresence(user.uid, isOnline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => di.sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider<ChatBloc>(
          create: (_) => di.sl<ChatBloc>(),
        ),
      ],
      child: MaterialApp(
        title: 'SakoOo Cafe',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Roboto',
          primaryColor: const Color(0xFF4E342E),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4E342E)),
        ),
        home: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              _updateStatus(true);
              // 🚨 التغيير الجوهري هنا: الانتقال لقائمة المحادثات الجديدة
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const ChatListPage()), // ✅ تم التعديل هنا
                (route) => false,
              );
            }
          },
          builder: (context, state) {
            // في حالة كان المستخدم مسجلاً دخوله بالفعل عند فتح التطبيق
            if (state is Authenticated) {
              return const ChatListPage(); // ✅ ضمان ظهور الصفحة الجديدة عند إعادة التشغيل
            }
            if (state is AuthLoading) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}
