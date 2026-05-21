import 'dart:async';
import 'package:flutter/material.dart';

import 'update_password_screen.dart';

class AuthResetScreen extends StatefulWidget {
  const AuthResetScreen({super.key});

  @override
  State<AuthResetScreen> createState() =>
      _AuthResetScreenState();
}

class _AuthResetScreenState
    extends State<AuthResetScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  late Animation<double> _scaleAnimation;

  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration:
      const Duration(milliseconds: 800),
    );

    _scaleAnimation =
        Tween<double>(
          begin: 0,
          end: 1,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.elasticOut,
          ),
        );

    _fadeAnimation =
        Tween<double>(
          begin: 0,
          end: 1,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeIn,
          ),
        );

    _controller.forward();

    // AUTO REDIRECT
    Timer(
      const Duration(seconds: 2),
          () {

        if (mounted) {

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
              const UpdatePasswordScreen(),
            ),
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFEAF4F4),

      body: Center(

        child: FadeTransition(

          opacity: _fadeAnimation,

          child: Column(

            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              // ICON
              ScaleTransition(

                scale: _scaleAnimation,

                child: Container(

                  width: 100,
                  height: 100,

                  decoration: const BoxDecoration(
                    color: Color(0xFF2AACAC),
                    shape: BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // TITLE
              const Text(
                'Verifikasi Berhasil!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                  FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),

              const SizedBox(height: 8),

              // SUBTITLE
              const Text(
                'Link reset password berhasil diverifikasi.\nSilakan buat password baru.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 32),

              // LABEL
              Container(

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: const Color(
                    0xFF2AACAC,
                  ).withOpacity(0.1),

                  borderRadius:
                  BorderRadius.circular(
                    20,
                  ),
                ),

                child: const Text(
                  'SIDIAM • Noise Monitoring',
                  style: TextStyle(
                    fontSize: 12,
                    color:
                    Color(0xFF2AACAC),
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // BUTTON
              ElevatedButton(

                onPressed: () {

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                      const UpdatePasswordScreen(),
                    ),
                  );
                },

                style:
                ElevatedButton.styleFrom(

                  backgroundColor:
                  const Color(
                    0xFF2AACAC,
                  ),

                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 14,
                  ),

                  shape:
                  RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(
                      12,
                    ),
                  ),
                ),

                child: const Text(
                  'Lanjut',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                    FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'Mengarahkan ke halaman reset password...',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}