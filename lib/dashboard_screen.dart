import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import 'settings_screen.dart';
import 'monitoring_screen.dart';
import 'riwayat_screen.dart';
import 'sidebar.dart';

import 'dart:math';
import 'dart:async';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnimation;
  late Timer _clockTimer;
  int _selectedIndex = 0;
  double _dbValue = 0;
  String _currentTime = '';
  bool _isLoading = true;
  List<Map<String, dynamic>> _riwayat = [];
  List<double> _chartData = [];
  bool _hasSensorData = true;
  String _selectedSensor = 'Sensor 1';

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _gaugeAnimation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(parent: _gaugeController, curve: Curves.easeOut),
    );
    _updateClock();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateClock();
    });
    _fetchData();
    _subscribeRealtime();
  }

  void _updateClock() {
    final now = DateTime.now();
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    setState(() {
      _currentTime =
      '${now.day} ${months[now.month]} ${now.year}, ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} WIB';
    });
  }

  Future<void> _fetchData() async {
    try {
      // REALTIME ATAS
      final latest = await supabase
          .from('noise_realtime')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .single();

      // SEMUA DATA RIWAYAT
      final response = await supabase
          .from('noise_realtime')
          .select()
          .order('created_at', ascending: false);

      // FILTER 5 MENIT
      final filtered = <dynamic>[];

      DateTime? lastAdded;

      for (final item in response) {
        final current =
        DateTime.parse(item['created_at']);

        if (lastAdded == null ||
            lastAdded!
                .difference(current)
                .inMinutes >=
                5) {
          filtered.add(item);
          lastAdded = current;
        }

        // maksimal 5 card
        if (filtered.length >= 5) break;
      }

      setState(() {
        _riwayat =
        List<Map<String, dynamic>>.from(filtered);

        _chartData = _riwayat
            .reversed
            .map(
              (e) =>
              (e['db_value'] as num).toDouble(),
        )
            .toList();
      });

      // GAUGE REALTIME
      _updateGauge(
        latest['db_value'].toDouble(),
      );
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _subscribeRealtime() {
    supabase
        .channel('noise_realtime_channel')
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'noise_realtime',
      callback: (payload) {
        final newData = payload.newRecord;
        if (newData.isNotEmpty) {
          final db = (newData['db_value'] as num).toDouble();
          final status = newData['status'] as String;

          // Kirim notifikasi kalau BERBAHAYA
          if (db >= 85) {
            OneSignal.Notifications.permission;
            _sendNotification(db, status);
          }

          _updateGauge(db);
          _fetchData();
        }
      },
    )
        .subscribe();
  }

  void _sendNotification(double db, String status) {
    // Local notification via OneSignal
    OneSignal.InAppMessages.addTrigger('show_alert', 'true');
  }

  void _updateGauge(double newDb) {
    setState(() {
      _dbValue = newDb;
      _isLoading = false;
    });

    _gaugeAnimation = Tween<double>(
      begin: _gaugeAnimation.value,
      end: _dbValue / 120,
    ).animate(CurvedAnimation(
      parent: _gaugeController,
      curve: Curves.easeOut,
    ));
    _gaugeController
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _clockTimer.cancel();
    super.dispose();
  }

  String _getStatus(double db) {
    if (db < 85) return 'AMAN';
    return 'BERBAHAYA';
  }

  Color _getStatusColor(double db) {
    if (db < 85) return const Color(0xFF2AACAC);
    return const Color(0xFFFF0000);
  }

  // ── Body Dashboard ────────────────────────────────────────────────────────
  Widget _buildDashboardBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, User!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    'Pantau kebisingan secara real-time.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF2AACAC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, color: Colors.white, size: 8),
                    SizedBox(width: 4),
                    Text(
                      'Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedSensor,
                isExpanded: true,
                icon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF2AACAC),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Sensor 1',
                    child: Text(
                      'Sensor 1 - Hall Atas',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Sensor 2',
                    child: Text(
                      'Sensor 2 - Hall Bawah',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Sensor 3',
                    child: Text(
                      'Sensor 3 - Peron 1',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Sensor 4',
                    child: Text(
                      'Sensor 4 - Peron 2',
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Sensor 5',
                    child: Text(
                      'Sensor 5 - Area Gate',
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedSensor = value!;

                    // sementara cuma sensor 1 aktif
                    _hasSensorData =
                        _selectedSensor == 'Sensor 1';
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 16),
          // Gauge card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 160,
                  child: !_hasSensorData
                      ? const Center(
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.sensors_off,
                          size: 40,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Sensor belum aktif',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                      : _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF2AACAC),
                    ),
                  )
                      : AnimatedBuilder(
                    animation: _gaugeAnimation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: GaugePainter(
                          progress: _gaugeAnimation.value,
                          color: _getStatusColor(_dbValue),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(_dbValue)
                                      .withOpacity(0.1),
                                  borderRadius:
                                  BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getStatus(_dbValue),
                                  style: TextStyle(
                                    color: _getStatusColor(_dbValue),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text:
                                      _dbValue.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                    const TextSpan(
                                      text: ' dB',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                _currentTime,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Mini chart
                SizedBox(
                  height: 60,
                  child: CustomPaint(
                    painter: MiniChartPainter(data: _chartData),
                    size: const Size(double.infinity, 60),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        // ICON
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEBEB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.volume_up,
                            color: Color(0xFFFF4D4D),
                            size: 22,
                          ),
                        ),

                        const SizedBox(width: 14),

                        // BATAS BISING
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Batas Bising',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),

                            SizedBox(height: 2),

                            Text(
                              '85 dB',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFF4D4D),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(width: 20),

                        // GARIS PEMBATAS
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.grey.shade300,
                        ),

                        const SizedBox(width: 20),

                        // KETERANGAN
                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Ambang batas kebisingan untuk kategori',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),

                              SizedBox(height: 4),

                              Text(
                                'BERBAHAYA',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF4D4D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          const SizedBox(height: 16),

          // Riwayat terbaru
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Riwayat Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF2AACAC),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

                    // List riwayat dari Supabase
                ..._riwayat.map((item) {
                  final db = (item['db_value'] as num).toDouble();

                  final dt = DateTime.parse(item['created_at']).toLocal();

                  final time =
                      '${dt.day} ${_bulan(dt.month)} ${dt.year}, '
                      '${dt.hour.toString().padLeft(2, '0')}:'
                      '${dt.minute.toString().padLeft(2, '0')}';

                  // DATA SENSOR
                  final sensor = item['sensor'] ?? 'Sensor 1';
                  final lokasi = item['lokasi'] ?? 'Hall Atas';

                  // STATUS
                  final isDanger = db > 85;

                  final status = isDanger ? 'BERBAHAYA' : 'AMAN';

                  final color =
                  isDanger
                      ? const Color(0xFFFF0000)
                      : const Color(0xFF2AACAC);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // ICON
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.volume_up,
                                color: color,
                                size: 24,
                              ),
                            ),

                            const SizedBox(width: 14),

                            // SENSOR & LOKASI
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sensor,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFF1A1A1A),
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        size: 14,
                                        color: Color(0xFF2AACAC),
                                      ),

                                      const SizedBox(width: 4),

                                      Expanded(
                                        child: Text(
                                          lokasi,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // DB
                            Text(
                              '${db.toStringAsFixed(1)} dB',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: color,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // STATUS
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: color,
                                ),
                              ),
                            ),

                            // WAKTU
                            Text(
                              '$time WIB',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
        ],
      ),
    )]
    ));
  }
  String _bulan(int month) {
    const bulan = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return bulan[month];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF4F4),
      drawer: SideBar(
        selectedIndex: _selectedIndex,
        onItemSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Color(0xFF1A1A1A)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          _selectedIndex == 0
              ? 'Dashboard'
              : _selectedIndex == 1
              ? 'Monitoring'
              : _selectedIndex == 2
              ? 'Riwayat'
              : 'Setelan',
          style: const TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Color(0xFF1A1A1A)),
                onPressed: () {},
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF6B6B),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),

      // ── IndexedStack: semua tab dalam 1 Scaffold ────────────────────────
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Index 0 - Dashboard
          _buildDashboardBody(),

          // Index 1 - Monitoring
          const MonitoringScreen(),

          // Index 2 - Riwayat
          const RiwayatScreen(),

          // Index 3 - Setelan
          const SettingsScreen(),
        ],
      ),

      // Bottom navigation
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2AACAC),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.graphic_eq_outlined),
            activeIcon: Icon(Icons.graphic_eq),
            label: 'Monitoring',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Setelan',
          ),
        ],
      ),
    );
  }
}

// ─── Gauge Painter ────────────────────────────────────────────────────────────
class GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.42;

    final bgPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, pi, false, bgPaint,
    );

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, pi * progress, false, progressPaint,
    );
  }

  @override
  bool shouldRepaint(GaugePainter oldDelegate) => true;
}

// ─── Mini Chart Painter ───────────────────────────────────────────────────────
class MiniChartPainter extends CustomPainter {
  final List<double> data;
  MiniChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF2AACAC)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = const Color(0xFF2AACAC).withOpacity(0.1)
      ..style = PaintingStyle.fill;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final minDb = data.reduce((a, b) => a < b ? a : b);
    final maxDb = data.reduce((a, b) => a > b ? a : b);
    final range = (maxDb - minDb) == 0 ? 1 : (maxDb - minDb);

    final points = List.generate(data.length, (i) {
      final x = i * size.width / (data.length - 1);
      final y = size.height * 0.8 -
          ((data[i] - minDb) / range) * size.height * 0.7;
      return Offset(x, y);
    });

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final cp1 =
      Offset((points[i].dx + points[i + 1].dx) / 2, points[i].dy);
      final cp2 =
      Offset((points[i].dx + points[i + 1].dx) / 2, points[i + 1].dy);
      path.cubicTo(
          cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i + 1].dx, points[i + 1].dy);
    }

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = const Color(0xFF2AACAC));
    }

    canvas.drawCircle(points.last, 5, Paint()..color = const Color(0xFF2AACAC));

    textPainter.text = TextSpan(
      text: '${maxDb.toStringAsFixed(0)} dB',
      style: const TextStyle(color: Color(0xFF2AACAC), fontSize: 9),
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(2, 0));

    textPainter.text = TextSpan(
      text: '${minDb.toStringAsFixed(0)} dB',
      style: const TextStyle(color: Colors.grey, fontSize: 9),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(2, size.height - 12));
  }

  @override
  bool shouldRepaint(MiniChartPainter oldDelegate) =>
      oldDelegate.data != data;
}