import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  final supabase = Supabase.instance.client;
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _allData = [];
  List<Map<String, dynamic>> _filteredData = [];
  bool _isLoading = true;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchData() async {
    try {
      final data = await supabase
          .from('noise_history')
          .select()
          .order('created_at', ascending: false)
          .limit(100);

      setState(() {
        _allData = List<Map<String, dynamic>>.from(data);
        _filteredData = _allData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filterData(String query) {
    setState(() {
      _filteredData = _allData.where((item) {
        final status = item['status'].toString().toLowerCase();
        final db = item['db_value'].toString();
        return status.contains(query.toLowerCase()) ||
            db.contains(query);
      }).toList();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2AACAC),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _filteredData = _allData.where((item) {
          final dt = DateTime.parse(item['created_at']).toLocal();
          return dt.year == picked.year &&
              dt.month == picked.month &&
              dt.day == picked.day;
        }).toList();
      });
    }
  }

  void _clearFilter() {
    setState(() {
      _selectedDate = null;
      _filteredData = _allData;
      _searchController.clear();
    });
  }

  String _getStatus(double db) {
    if (db < 85) return 'AMAN';
    return 'BERBAHAYA';
  }

  Color _getStatusColor(double db) {
    if (db < 85) return Colors.green;
    return const Color(0xFFFF6B6B);
  }

  IconData _getStatusIcon(double db) {
    if (db < 85) return Icons.check_circle;
    return Icons.warning;
  }

  // Group data by date
  Map<String, List<Map<String, dynamic>>> _groupByDate() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (final item in _filteredData) {
      final dt = DateTime.parse(item['created_at']).toLocal();
      const months = [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
        'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
      ];
      final key = '${dt.day} ${months[dt.month]} ${dt.year}';
      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(item);
    }
    return grouped;
  }

  // Summary stats
  int get _totalDeteksi => _filteredData.length;

  double get _rataRata {
    if (_filteredData.isEmpty) return 0;
    final sum = _filteredData.fold<double>(
        0, (a, b) => a + (b['db_value'] as num).toDouble());
    return sum / _filteredData.length;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByDate();

    return Container(
      color: const Color(0xFFEAF4F4),
      child: Column(
        children: [
          // Search & filter bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterData,
                    decoration: InputDecoration(
                      hintText: 'Cari status atau nilai dB...',
                      hintStyle:
                      const TextStyle(color: Colors.grey, fontSize: 13),
                      prefixIcon:
                      const Icon(Icons.search, color: Colors.grey, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear,
                            color: Colors.grey, size: 18),
                        onPressed: _clearFilter,
                      )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      filled: true,
                      fillColor: const Color(0xFFEAF4F4),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _pickDate,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: _selectedDate != null
                          ? const Color(0xFF2AACAC)
                          : const Color(0xFFEAF4F4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.calendar_month,
                      color: _selectedDate != null
                          ? Colors.white
                          : const Color(0xFF2AACAC),
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Summary stats
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                _StatItem(
                  icon: Icons.graphic_eq,
                  value: '$_totalDeteksi',
                  label: 'Total Deteksi',
                  color: const Color(0xFF2AACAC),
                ),
                const SizedBox(width: 16),
                _StatItem(
                  icon: Icons.bar_chart,
                  value: '${_rataRata.toStringAsFixed(1)} dB',
                  label: 'Rata-rata Intensitas',
                  color: _rataRata >= 85 ? const Color(0xFFFF6B6B) : Colors.green,
                ),
                if (_selectedDate != null) ...[
                  const Spacer(),
                  TextButton(
                    onPressed: _clearFilter,
                    child: const Text('Reset',
                        style: TextStyle(
                            color: Color(0xFF2AACAC), fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 8),

          // List riwayat
          Expanded(
            child: _isLoading
                ? const Center(
                child: CircularProgressIndicator(
                    color: Color(0xFF2AACAC)))
                : _filteredData.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 60, color: Colors.grey),
                  SizedBox(height: 12),
                  Text('Tidak ada data',
                      style: TextStyle(
                          color: Colors.grey, fontSize: 16)),
                ],
              ),
            )
                : RefreshIndicator(
              color: const Color(0xFF2AACAC),
              onRefresh: _fetchData,
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: grouped.length,
                itemBuilder: (context, index) {
                  final date =
                  grouped.keys.elementAt(index);
                  final items = grouped[date]!;

                  return Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      // Header tanggal
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                            16, 12, 16, 8),
                        child: Text(
                          date,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),

                      // Items per tanggal
                      ...items.map((item) {
                        final db = (item['db_value'] as num)
                            .toDouble();
                        final status = _getStatus(db);
                        final color = _getStatusColor(db);
                        final icon = _getStatusIcon(db);
                        final dt = DateTime.parse(
                            item['created_at'])
                            .toLocal();
                        final time =
                            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';

                        return Container(
                          margin: const EdgeInsets.fromLTRB(
                              16, 0, 16, 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            contentPadding:
                            const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6),
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                color.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon,
                                  color: color, size: 20),
                            ),
                            title: Text(
                              '${db.toStringAsFixed(1)} dB',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1A1A1A),
                              ),
                            ),
                            subtitle: Row(
                              children: [
                                const Icon(
                                    Icons.access_time,
                                    size: 12,
                                    color: Colors.grey),
                                const SizedBox(width: 4),
                                Text(
                                  '$time WIB',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: Column(
                              mainAxisAlignment:
                              MainAxisAlignment.center,
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${db.toStringAsFixed(1)} dB',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                  ),
                                ),
                                Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat Item ─────────────────────────────────────────────────────────────────
class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style:
              const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}