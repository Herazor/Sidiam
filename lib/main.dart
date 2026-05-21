import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'splash_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'auth_callback_screen.dart';
import 'auth_reset_screen.dart';
import 'change_password_screen.dart';
import 'admin_screen.dart';
import 'reset_password_screen.dart';
import 'update_password_screen.dart';
import 'services/notification_service.dart';
import 'bantuan_screen.dart';
import 'forgot_password.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  await NotificationService.init();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  final _navigatorKey =
  GlobalKey<NavigatorState>();

  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
  }

  void _handleUri(Uri uri) {
    print('FULL URI: $uri');
    print('HOST: ${uri.host}');
    print('TYPE: ${uri.queryParameters['type']}');
    print('FRAGMENT: ${uri.fragment}');

    // HANDLE LOGIN CALLBACK (verifikasi email)
    if (uri.host == 'login-callback') {
      final type = uri.queryParameters['type'];
      final fragment = uri.fragment;

      if (type == 'recovery' || fragment.contains('type=recovery')) {
        _navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(
            builder: (_) => const AuthResetScreen(),
          ),
        );
      } else {
        _navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(
            builder: (_) => const AuthCallbackScreen(),
          ),
        );
      }
    }

    // HANDLE reset-callback (lupa password dari login)
    else if (uri.host == 'reset-callback') {
      _navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(
          builder: (_) => const ResetPasswordScreen(),
        ),
      );
    }

    // HANDLE reset-password (ganti password dari setelan)
    else if (uri.host == 'reset-password') {
      _navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(
          builder: (_) => const UpdatePasswordScreen(),
        ),
      );
    }
  }


  void _showRecoveryDialog() {

    showDialog(

      context: _navigatorKey.currentContext!,

      barrierDismissible: false,

      builder: (context) {

        return Dialog(

          backgroundColor: Colors.white,

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(28),
          ),

          child: Padding(

            padding: const EdgeInsets.all(28),

            child: Column(

              mainAxisSize: MainAxisSize.min,

              children: [

                // ICON
                Container(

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

                const SizedBox(height: 24),

                // TITLE
                const Text(
                  'Verifikasi Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),

                const SizedBox(height: 10),

                // DESC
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

                // BUTTON
                SizedBox(

                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(

                    onPressed: () {

                      Navigator.pop(context);

                      _navigatorKey.currentState
                          ?.pushReplacement(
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

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),
                    ),

                    child: const Text(
                      'Lanjut',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _initDeepLinks() {

    _appLinks = AppLinks();

    // Saat app sudah terbuka
    _appLinks.uriLinkStream.listen(
          (uri) {
        if (uri != null) {
          _handleUri(uri);
        }
      },
    );

    // Saat app dibuka dari kondisi mati
    _appLinks.getInitialLink().then(
          (uri) {
        if (uri != null) {
          _handleUri(uri);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      navigatorKey: _navigatorKey,

      title: 'SIDIAM',

      debugShowCheckedModeBanner: false,

      initialRoute: '/',

      routes: {

        '/': (context) => const AuthGate(),

        '/login': (context) =>
        const LoginScreen(),

        '/register': (context) =>
        const RegisterScreen(),

        '/home': (context) =>
        const DashboardScreen(),

        '/auth-callback': (context) =>
        const AuthCallbackScreen(),

        '/settings': (context) =>
        const SettingsScreen(),

        '/change-password': (context) =>
        const ChangePasswordScreen(),

        '/reset-password': (context) =>
        const ResetPasswordScreen(),

        '/update-password': (context) =>
        const UpdatePasswordScreen(),

        '/forgot-password': (context) =>
        const ForgotPasswordScreen(),

        '/bantuan': (context) =>
        const BantuanScreen(),

        '/admin': (context) =>
        const AdminScreen(),
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() =>
      _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {

    await Future.delayed(
      const Duration(seconds: 3),
    );

    final session =
        Supabase.instance.client.auth.currentSession;

    if (session != null) {

      try {

        final userData =
        await Supabase.instance.client
            .from('users')
            .select('role')
            .eq('id', session.user.id)
            .single();

        final role =
        userData['role'] as String;

        if (mounted) {

          if (role == 'admin') {

            Navigator.pushReplacementNamed(
              context,
              '/admin',
            );

          } else {

            Navigator.pushReplacementNamed(
              context,
              '/home',
            );
          }
        }

      } catch (e) {

        if (mounted) {

          Navigator.pushReplacementNamed(
            context,
            '/login',
          );
        }
      }

    } else {

      if (mounted) {

        Navigator.pushReplacementNamed(
          context,
          '/login',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}