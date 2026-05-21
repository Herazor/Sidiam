import 'package:flutter/material.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState
    extends State<NotificationSettingsPage> {

  bool notifAktif = true;
  bool getaran = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {

    final prefs =
    await SharedPreferences.getInstance();

    setState(() {

      notifAktif =
          prefs.getBool('notifAktif') ?? true;


      getaran =
          prefs.getBool('getaran') ?? true;

    });
  }

  Future<void> _saveSettings() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool(
      'notifAktif',
      notifAktif,
    );


    await prefs.setBool(
      'getaran',
      getaran,
    );

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF4F7F7),

      appBar: AppBar(

        backgroundColor:
        const Color(0xFF12B3B2),

        elevation: 0,

        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 22,
          ),

          onPressed: () {
            Navigator.pop(context);
          },
        ),

        title: const Text(
          'Notifikasi Paparan Tinggi',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            Container(

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                BorderRadius.circular(18),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(
                      0.03,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Row(

                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,

                children: [

                  const Expanded(

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(
                          'Aktifkan Notifikasi',

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 6),

                        Text(
                          'Notifikasi aktif saat '
                              'nilai TWA melebihi 85 dB.',

                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Switch(

                    value: notifAktif,

                    activeColor:
                    const Color(0xFF12B3B2),

                    onChanged: (value) async {

                      setState(() {
                        notifAktif = value;
                      });

                      _saveSettings();

                      if (value) {

                        // AKTIFKAN PUSH NOTIF
                        OneSignal.User.pushSubscription.optIn();

                      } else {

                        // NONAKTIFKAN PUSH NOTIF
                        OneSignal.User.pushSubscription.optOut();
                      }
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(

              'Kondisi Notifikasi',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(

              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                BorderRadius.circular(18),

                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(
                      0.03,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: const Row(

                children: [

                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                  ),

                  SizedBox(width: 12),

                  Expanded(

                    child: Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(
                          'TWA ≥ 85 dB',

                          style: TextStyle(
                            fontSize: 15,
                            fontWeight:
                            FontWeight.w600,
                          ),
                        ),

                        SizedBox(height: 4),

                        Text(
                          'Kategori Berbahaya',

                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(

              'Metode Notifikasi',

              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            _buildNotifTile(
              title: 'Getaran',
              value: getaran,
              onChanged: (v) {

                setState(() {
                  getaran = v;
                });

                _saveSettings();
              },
            ),

            const SizedBox(height: 12),

          ],
        ),
      ),
    );
  }

  Widget _buildNotifTile({

    required String title,

    required bool value,

    required Function(bool) onChanged,
  }) {

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 14,
      ),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
        BorderRadius.circular(18),

        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(
              0.03,
            ),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Row(

        mainAxisAlignment:
        MainAxisAlignment.spaceBetween,

        children: [

          Text(
            title,

            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),

          Switch(

            value: value,

            activeColor:
            const Color(0xFF12B3B2),

            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}