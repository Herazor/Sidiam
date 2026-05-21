import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _twaData = [];
  Map<String, dynamic>? _latestTwa;
  bool _isLoading = true;
  String _selectedLingkungan = 'Sensor 1 (Hall Atas)';

  final List<String> _lingkunganList = [
    'Sensor 1 (Hall Atas)',
    'Sensor 2 (Hall Bawah)',
    'Sensor 3 (Peron 1)',
    'Sensor 4 (Peron 2)',
    'Sensor 5 (Area Gate)',
  ];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final data = await supabase
          .from('noise_twa')
          .select()
          .order('created_at', ascending: true)
          .limit(20);

      final latest = await supabase
          .from('noise_twa')
          .select()
          .order('created_at', ascending: false)
          .limit(1)
          .single();

      setState(() {
        _twaData = List<Map<String, dynamic>>.from(data);
        _latestTwa = latest;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  String _getStatus(double twa) {
    if (twa < 55) return 'TENANG';
    if (twa < 85) return 'SEDANG';
    return 'TINGGI';
  }

  Color _getStatusColor(double twa) {
    if (twa < 55) return const Color(0xFF2AACAC);
    if (twa < 85) return const Color(0xFFFFB300);
    return const Color(0xFFFF6B6B);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEAF4F4),
      child: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: Color(0xFF2AACAC)))
          : _selectedLingkungan != 'Sensor 1 (Hall Atas)'
          ? SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Text('Sensor',
                      style: TextStyle(
                          fontSize: 13, color: Colors.grey)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedLingkungan,
                        isExpanded: true,
                        icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF2AACAC)),
                        items: _lingkunganList
                            .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text(e,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight:
                                  FontWeight.w600)),
                        ))
                            .toList(),
                        onChanged: (val) => setState(
                                () => _selectedLingkungan = val!),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 120),
            const Center(
              child: Column(
                children: [
                  Icon(Icons.sensors_off,
                      size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Sensor Belum Aktif',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sensor ini belum terpasang.',
                    style:
                    TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      )
          : RefreshIndicator(
        color: const Color(0xFF2AACAC),
        onRefresh: _fetchData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dropdown lingkungan
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Text(
                      'Sensor',
                      style: TextStyle(fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLingkungan,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down,
                              color: Color(0xFF2AACAC)),
                          items: _lingkunganList
                              .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight:
                                    FontWeight.w600)),
                          ))
                              .toList(),
                          onChanged: (val) {
                            setState(
                                    () => _selectedLingkungan = val!);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Grafik
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Grafik Tingkat Kebisingan (dB)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: _twaData.isEmpty
                          ? const Center(
                          child: Text('Belum ada data',
                              style: TextStyle(
                                  color: Colors.grey)))
                          : CustomPaint(
                        painter: TwaChartPainter(
                            data: _twaData),
                        size: const Size(double.infinity, 200),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _LegendItem(
                            color: const Color(0xFFFF6B6B),
                            label: 'Tinggi'),
                        const SizedBox(width: 12),
                        _LegendItem(
                            color: const Color(0xFFFFB300),
                            label: 'Sedang'),
                        const SizedBox(width: 12),
                        _LegendItem(
                            color: const Color(0xFF2AACAC),
                            label: 'Tenang'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // TWA card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rata-rata Paparan (TWA) Saat Ini',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (_latestTwa != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                  (_latestTwa!['twa_value']
                                  as num)
                                      .toDouble())
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.volume_up,
                                  color: _getStatusColor(
                                      (_latestTwa!['twa_value']
                                      as num)
                                          .toDouble()),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _getStatus(
                                      (_latestTwa!['twa_value']
                                      as num)
                                          .toDouble()),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: _getStatusColor(
                                        (_latestTwa!['twa_value']
                                        as num)
                                            .toDouble()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${(_latestTwa!['twa_value'] as num).toStringAsFixed(1)} dB',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                        ] else
                          const Text('Belum ada data',
                              style:
                              TextStyle(color: Colors.grey)),
                      ],
                    ),

                    if (_latestTwa != null) ...[
                      const SizedBox(height: 16),
                      // Detail dB min, max, avg
                      Row(
                        children: [
                          Expanded(
                            child: _DetailCard(
                              label: 'dB Min',
                              value:
                              '${(_latestTwa!['db_min'] as num?)?.toStringAsFixed(1) ?? '-'} dB',
                              color: const Color(0xFF2AACAC),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DetailCard(
                              label: 'dB Max',
                              value:
                              '${(_latestTwa!['db_max'] as num?)?.toStringAsFixed(1) ?? '-'} dB',
                              color: const Color(0xFFFF6B6B),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _DetailCard(
                              label: 'dB Avg',
                              value:
                              '${(_latestTwa!['db_avg'] as num?)?.toStringAsFixed(1) ?? '-'} dB',
                              color: const Color(0xFFFFB300),
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Catatan
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4F4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline,
                              color: Color(0xFF2AACAC), size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Catatan:\nNilai TWA dihitung berdasarkan rata-rata paparan kebisingan selama durasi terpilih.',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                  height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Legend Item ───────────────────────────────────────────────────────────────
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}

// ── Detail Card ───────────────────────────────────────────────────────────────
class _DetailCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _DetailCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color)),
        ],
      ),
    );
  }
}

// ── TWA Chart Painter ─────────────────────────────────────────────────────────
class TwaChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;

  TwaChartPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    const double paddingLeft = 40;
    const double paddingBottom = 30;
    const double paddingTop = 10;
    const double paddingRight = 10;

    final chartWidth = size.width - paddingLeft - paddingRight;
    final chartHeight = size.height - paddingBottom - paddingTop;

    // Ambil nilai TWA
    final values = data
        .map((e) => (e['twa_value'] as num).toDouble())
        .toList();

    final minVal = 40.0;
    final maxVal = 100.0;
    final range = maxVal - minVal;

    // Garis threshold
    final thresholdPaint = Paint()
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Garis tinggi (85)
    final y85 = paddingTop + chartHeight * (1 - (85 - minVal) / range);
    thresholdPaint.color = const Color(0xFFFF6B6B).withOpacity(0.5);
    canvas.drawLine(
      Offset(paddingLeft, y85),
      Offset(size.width - paddingRight, y85),
      thresholdPaint..strokeWidth = 1,
    );

    // Garis sedang (55)
    final y55 = paddingTop + chartHeight * (1 - (55 - minVal) / range);
    thresholdPaint.color = const Color(0xFFFFB300).withOpacity(0.5);
    canvas.drawLine(
      Offset(paddingLeft, y55),
      Offset(size.width - paddingRight, y55),
      thresholdPaint..strokeWidth = 1,
    );

    // Label Y axis
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (final val in [40, 60, 80, 100]) {
      final y = paddingTop + chartHeight * (1 - (val - minVal) / range);
      textPainter.text = TextSpan(
        text: '$val',
        style: const TextStyle(fontSize: 9, color: Colors.grey),
      );
      textPainter.layout();
      textPainter.paint(
          canvas, Offset(0, y - textPainter.height / 2));
    }

    // Buat points
    final points = List.generate(values.length, (i) {
      final x = paddingLeft + i * chartWidth / (values.length - 1);
      final y = paddingTop +
          chartHeight * (1 - (values[i] - minVal) / range);
      return Offset(x, y);
    });

    // Fill area
    final fillPath = Path();
    fillPath.moveTo(points[0].dx, paddingTop + chartHeight);
    fillPath.lineTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final cp1 = Offset(
          (points[i].dx + points[i + 1].dx) / 2, points[i].dy);
      final cp2 = Offset(
          (points[i].dx + points[i + 1].dx) / 2, points[i + 1].dy);
      fillPath.cubicTo(
          cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i + 1].dx, points[i + 1].dy);
    }
    fillPath.lineTo(points.last.dx, paddingTop + chartHeight);
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..color = const Color(0xFF2AACAC).withOpacity(0.1)
        ..style = PaintingStyle.fill,
    );

    // Garis chart
    final linePath = Path();
    linePath.moveTo(points[0].dx, points[0].dy);
    for (int i = 0; i < points.length - 1; i++) {
      final cp1 = Offset(
          (points[i].dx + points[i + 1].dx) / 2, points[i].dy);
      final cp2 = Offset(
          (points[i].dx + points[i + 1].dx) / 2, points[i + 1].dy);
      linePath.cubicTo(
          cp1.dx, cp1.dy, cp2.dx, cp2.dy, points[i + 1].dx, points[i + 1].dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFF2AACAC)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Titik data
    for (final point in points) {
      canvas.drawCircle(
          point, 3, Paint()..color = const Color(0xFF2AACAC));
    }

    // Label X axis (waktu)
    // Label X axis (tanggal)
    final step = max(1, (data.length / 4).round());
    for (int i = 0; i < data.length; i += step) {
      final dt = DateTime.parse(data[i]['created_at']).toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      final label = '${dt.day} ${months[dt.month]}';
      final x = paddingLeft + i * chartWidth / (data.length - 1);

      textPainter.text = TextSpan(
        text: label,
        style: const TextStyle(fontSize: 9, color: Colors.grey),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2,
            size.height - paddingBottom + 4),
      );
    }
  }

  @override
  bool shouldRepaint(TwaChartPainter oldDelegate) => true;
}