import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'user_detail_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;

  // ── State untuk Dashboard ─────────────────────────────────────────────────
  late AnimationController _gaugeController;
  late Animation<double> _gaugeAnimation;
  late Timer _clockTimer;
  double _dbValue = 0;
  String _currentTime = '';
  bool _isLoading = true;
  List<Map<String, dynamic>> _riwayat = [];
  List<double> _chartData = [];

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
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateClock());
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
      final latest = await supabase
          .from('noise_realtime')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .single();

      final riwayat = await supabase
          .from('noise_realtime')
          .select()
          .order('created_at', ascending: false)
          .limit(4);

      setState(() {
        _riwayat = List<Map<String, dynamic>>.from(riwayat);
        _chartData = _riwayat
            .reversed
            .map((e) => (e['db_value'] as num).toDouble())
            .toList();
      });
      _updateGauge(latest['db_value'].toDouble());
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _subscribeRealtime() {
    supabase
        .channel('noise_realtime_admin_channel')
        .onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'noise_realtime',
      callback: (payload) {
        final newData = payload.newRecord;
        if (newData.isNotEmpty) {
          _updateGauge(newData['db_value'].toDouble());
          _fetchData();
        }
      },
    )
        .subscribe();
  }

  void _updateGauge(double newDb) {
    setState(() {
      _dbValue = newDb;
      _isLoading = false;
    });
    _gaugeAnimation = Tween<double>(
      begin: _gaugeAnimation.value,
      end: _dbValue / 120,
    ).animate(CurvedAnimation(parent: _gaugeController, curve: Curves.easeOut));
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
    if (db < 55) return 'AMAN';
    if (db < 85) return 'BISING';
    return 'BERBAHAYA';
  }

  Color _getStatusColor(double db) {
    if (db < 55) return const Color(0xFF2AACAC);
    if (db < 85) return const Color(0xFFFF6B6B);
    return const Color(0xFFFF0000);
  }

  // ── Build Dashboard Body ──────────────────────────────────────────────────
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
                    'Halo, Admin!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  Text(
                    'Pantau kebisingan secara real-time.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2AACAC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle,
                        color: Colors.white,
                        size: 8),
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

          // Gauge Card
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
                  child: _isLoading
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
                            mainAxisAlignment:
                            MainAxisAlignment.end,
                            children: [

                              Container(
                                padding:
                                const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                  _getStatusColor(_dbValue)
                                      .withOpacity(0.1),
                                  borderRadius:
                                  BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getStatus(_dbValue),
                                  style: TextStyle(
                                    color:
                                    _getStatusColor(_dbValue),
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 4),

                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: _dbValue
                                          .toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontSize: 36,
                                        fontWeight:
                                        FontWeight.bold,
                                        color: Color(
                                            0xFF1A1A1A),
                                      ),
                                    ),

                                    const TextSpan(
                                      text: ' dB',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Color(
                                            0xFF1A1A1A),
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

                // Mini Chart
                SizedBox(
                  height: 60,
                  child: CustomPaint(
                    painter:
                    MiniChartPainter(data: _chartData),
                    size:
                    const Size(double.infinity, 60),
                  ),
                ),

                const SizedBox(height: 16),

                // Batas Bising
                Center(
                  child: Container(
                    width: 170,
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEEEE),
                      borderRadius:
                      BorderRadius.circular(12),
                    ),

                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        Icon(
                          Icons.volume_up,
                          color: Color(0xFFFF6B6B),
                          size: 20,
                        ),

                        SizedBox(width: 8),

                        Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [

                            Text(
                              'Batas Bising',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),

                            Text(
                              '85 dB',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                FontWeight.bold,
                                color:
                                Color(0xFFFF6B6B),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),



          const SizedBox(height: 16),

          // Riwayat
          const Row(
            mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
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

          // List Riwayat
          ..._riwayat.map((item) {

            final db =
            (item['db_value'] as num).toDouble();

            final status =
            item['status'] as String;

            final dt = DateTime.parse(
                item['created_at'])
                .toLocal();

            final time =
                '${dt.day} ${_bulan(dt.month)} ${dt.year}, '
                '${dt.hour.toString().padLeft(2, '0')}:'
                '${dt.minute.toString().padLeft(2, '0')}:'
                '${dt.second.toString().padLeft(2, '0')}';

            final color = db < 55
                ? 0xFF2AACAC
                : db < 85
                ? 0xFFFF6B6B
                : 0xFFFF0000;

            return Container(
              margin:
              const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color:
                    Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),

              child: Row(
                children: [

                  Container(
                    width: 42,
                    height: 42,

                    decoration: BoxDecoration(
                      color:
                      Color(color).withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(10),
                    ),

                    child: Icon(
                      Icons.volume_up,
                      color: Color(color),
                      size: 20,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [

                        Text(
                          '${db.toStringAsFixed(1)} dB',
                          style: const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 15,
                            color:
                            Color(0xFF1A1A1A),
                          ),
                        ),

                        Text(
                          '$time WIB',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),

                    decoration: BoxDecoration(
                      color:
                      Color(color).withOpacity(0.1),
                      borderRadius:
                      BorderRadius.circular(20),
                    ),

                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight:
                        FontWeight.bold,
                        color: Color(color),
                      ),
                    ),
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Icon(Icons.menu, color: Color(0xFF1A1A1A)),
        title: Text(
          _selectedIndex == 0
              ? 'Dashboard'
              : _selectedIndex == 1
              ? 'Users'
              : _selectedIndex == 2
              ? 'Devices'
              : _selectedIndex == 3
              ? 'Lokasi'
              : 'Pengaturan',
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
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // Index 0 - Dashboard (tampilan dari dashboard_screen)
          _buildDashboardBody(),

          // Index 1 - Users
          const UsersScreen(),

          // Index 2 - Devices (placeholder)
          const Center(
            child: Text('Devices',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
          ),

          // Index 3 - Lokasi (placeholder)
          const Center(
            child: Text('Lokasi',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
          ),

          // Index 4 - Pengaturan
          const SettingsScreen(),
        ],
      ),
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
            icon: Icon(Icons.people_outline),
            activeIcon: Icon(Icons.people),
            label: 'Users',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.devices_outlined),
            activeIcon: Icon(Icons.devices),
            label: 'Devices',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.location_on_outlined),
            activeIcon: Icon(Icons.location_on),
            label: 'Lokasi',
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

// ─── Users Screen ─────────────────────────────────────────────────────────────
class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    try {
      final data = await supabase
          .from('users')
          .select()
          .neq('role', 'admin') // ← filter, tidak tampilkan admin
          .order('created_at', ascending: false);
      setState(() {
        _users = List<Map<String, dynamic>>.from(data);
        _filteredUsers = _users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filterUsers(String query) {
    setState(() {
      _filteredUsers = _users.where((user) {
        final email = user['email'].toString().toLowerCase();
        return email.contains(query.toLowerCase());
      }).toList();
    });
  }

  String _getInitials(String email) {
    final parts = email.split('@')[0];
    if (parts.length >= 2) return parts.substring(0, 2).toUpperCase();
    return parts.substring(0, 1).toUpperCase();
  }

  Color _getAvatarColor(String email) {
    final colors = [
      const Color(0xFF2AACAC),
      const Color(0xFF5C6BC0),
      const Color(0xFFEF5350),
      const Color(0xFFAB47BC),
      const Color(0xFF26A69A),
      const Color(0xFFEC407A),
    ];
    return colors[email.hashCode % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _filterUsers,
                  decoration: InputDecoration(
                    hintText: 'Cari user...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.filter_list, color: Color(0xFF2AACAC)),
              ),
            ],
          ),
        ),

        // List users
        Expanded(
          child: _isLoading
              ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2AACAC)))
              : RefreshIndicator(
            color: const Color(0xFF2AACAC),
            onRefresh: _fetchUsers,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredUsers.length,
              itemBuilder: (context, index) {
                final user = _filteredUsers[index];
                final email = user['email'] as String;
                final role = user['role'] as String;
                final isAdmin = role == 'admin';

                return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserDetailScreen(user: user),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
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
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: _getAvatarColor(email),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                _getInitials(email),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Email & role
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  email,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                ),
                                Text(
                                  isAdmin ? 'Admin' : 'User',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),

                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isAdmin
                                  ? const Color(0xFF2AACAC).withOpacity(0.1)
                                  : Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isAdmin ? 'Admin' : 'Aktif',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isAdmin
                                    ? const Color(0xFF2AACAC)
                                    : Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ));
              },
            ),
          ),
        ),

        // Total users
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Total ${_users.length} user',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ),
      ],
    );
  }
}

// ─── Gauge Painter ────────────────────────────────────────────────────────────
class AdminGaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  AdminGaugePainter({required this.progress, required this.color});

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
        Rect.fromCircle(center: center, radius: radius), pi, pi, false, bgPaint);

    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        pi, pi * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(AdminGaugePainter old) => true;
}

// ─── Mini Chart Painter ───────────────────────────────────────────────────────
class AdminMiniChartPainter extends CustomPainter {
  final List<double> data;
  AdminMiniChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final minDb = data.reduce((a, b) => a < b ? a : b);
    final maxDb = data.reduce((a, b) => a > b ? a : b);
    final range = (maxDb - minDb) == 0 ? 1 : (maxDb - minDb);

    final points = List.generate(data.length, (i) {
      final x = i * size.width / (data.length - 1);
      final y = size.height * 0.8 - ((data[i] - minDb) / range) * size.height * 0.7;
      return Offset(x, y);
    });

    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final cp1 = Offset((points[i].dx + points[i + 1].dx) / 2, points[i].dy);
      final cp2 = Offset((points[i].dx + points[i + 1].dx) / 2, points[i + 1].dy);
      path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i + 1].dx, points[i + 1].dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..color = const Color(0xFF2AACAC).withOpacity(0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF2AACAC)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = const Color(0xFF2AACAC));
    }
    canvas.drawCircle(points.last, 5, Paint()..color = const Color(0xFF2AACAC));
  }

  @override
  bool shouldRepaint(AdminMiniChartPainter old) => old.data != data;
}