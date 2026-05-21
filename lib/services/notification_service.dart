import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class NotificationService {

  // =========================
  // INIT
  // =========================
  static Future<void> init() async {

    OneSignal.initialize(
      '0525357c-a50c-4dfb-81fc-728a627569a7',
    );

    await OneSignal.Notifications
        .requestPermission(true);

    final permission =
        OneSignal.Notifications.permission;

    if (!permission) {

      print(
        "Notification ditolak user",
      );
    }

    OneSignal.Debug.setLogLevel(
      OSLogLevel.verbose,
    );
  }

  // =========================
  // LOGIN USER
  // =========================
  static Future<void> loginUser(
      String userId) async {

    OneSignal.login(userId);

    // trigger bahwa user sudah login
    OneSignal.InAppMessages.addTrigger(
      "user_logged_in",
      "true",
    );
  }

  // =========================
  // LOGOUT USER
  // =========================
  static Future<void> logoutUser() async {

    OneSignal.logout();

    OneSignal.InAppMessages.removeTrigger(
      "user_logged_in",
    );
  }

  // =========================
  // SHOW DANGER POPUP
  // =========================
  static Future<void> showDangerPopup() async {

    final prefs =
    await SharedPreferences.getInstance();

    bool notifAktif =
        prefs.getBool('notifAktif') ?? true;

    bool pushNotif =
        prefs.getBool('pushNotif') ?? true;

    // jika notif OFF
    if (!notifAktif || !pushNotif) {

      OneSignal.InAppMessages.removeTrigger(
        "noise_danger",
      );

      return;
    }

    bool getaran =
        prefs.getBool('getaran') ?? true;

    if (getaran) {

      Vibration.vibrate(
        duration: 1000,
      );
    }

    // tampilkan notif
    OneSignal.InAppMessages.addTrigger(
      "noise_danger",
      "true",
    );
  }

  // =========================
  // HIDE DANGER POPUP
  // =========================
  static void hideDangerPopup() {

    OneSignal.InAppMessages.removeTrigger(
      "noise_danger",
    );
  }
}