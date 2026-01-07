import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4E342E), Color(0xFF2D1B17)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.coffee_rounded,
              size: 100,
              color: Color(0xFFD7CCC8),
            ),
            const SizedBox(height: 20),
            const Text(
              'SakoOo Cafe',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'مرحباً بك في مجتمعنا الخاص',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFFBCAAA4),
              ),
            ),
            const SizedBox(height: 60),
            BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is AuthError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
                } else if (state is Authenticated) {
                  // يمكنك إضافة التنقل لاحقًا بعد إنشاء HomePage
                  // Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
                }
              },
              builder: (context, state) {
                if (state is AuthLoading) {
                  return const CircularProgressIndicator(color: Colors.white);
                }

                return ElevatedButton.icon(
                  onPressed: () {
                    context.read<AuthBloc>().add(SignInRequested());
                  },
                  icon: const Icon(Icons.login, color: Color(0xFF4E342E)),
                  label: const Text(
                    'تسجيل الدخول باستخدام جوجل',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD7CCC8),
                    foregroundColor: const Color(0xFF4E342E),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
