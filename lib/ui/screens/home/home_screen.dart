import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:irigasi_app/data/models/log_data.dart';
import 'package:irigasi_app/data/models/node_data.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref("log");
  List<LogData> _logs = [];
  String selectedNode = 'average'; // filter node aktif

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final snapshot = await _dbRef.get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      final logs = data.entries.map((e) {
        return LogData.fromMap(e.key, Map<String, dynamic>.from(e.value));
      }).toList();

      setState(() {
        _logs = logs;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime weekAgo = now.subtract(const Duration(days: 7));

    final filteredLogs = _logs
        .where((log) => log.timestamp.isAfter(weekAgo))
        .toList();

    // Kelompokkan data berdasarkan hari
    final dailyAverages = <DateTime, Map<String, double>>{};
    for (var log in filteredLogs) {
      final date = DateTime(
        log.timestamp.year,
        log.timestamp.month,
        log.timestamp.day,
      );
      NodeData nodeData;

      if (selectedNode == 'node1') {
        nodeData = log.node1;
      } else if (selectedNode == 'node2') {
        nodeData = log.node2;
      } else {
        nodeData = log.average;
      }

      if (!dailyAverages.containsKey(date)) {
        dailyAverages[date] = {
          'flowSum': nodeData.flow,
          'levelSum': nodeData.level,
          'tempSum': nodeData.temp,
          'count': 1,
        };
      } else {
        dailyAverages[date]!['flowSum'] =
            (dailyAverages[date]!['flowSum'] ?? 0) + nodeData.flow;
        dailyAverages[date]!['levelSum'] =
            (dailyAverages[date]!['levelSum'] ?? 0) + nodeData.level;
        dailyAverages[date]!['tempSum'] =
            (dailyAverages[date]!['tempSum'] ?? 0) + nodeData.temp;
        dailyAverages[date]!['count'] =
            (dailyAverages[date]!['count'] ?? 0) + 1;
      }
    }

    final dates = dailyAverages.keys.toList()..sort();
    final flowPoints = <FlSpot>[];
    final levelPoints = <FlSpot>[];
    final tempPoints = <FlSpot>[];

    for (int i = 0; i < dates.length; i++) {
      final avg = dailyAverages[dates[i]]!;
      final count = avg['count']!;
      flowPoints.add(FlSpot(i.toDouble(), avg['flowSum']! / count));
      levelPoints.add(FlSpot(i.toDouble(), avg['levelSum']! / count));
      tempPoints.add(FlSpot(i.toDouble(), avg['tempSum']! / count));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Irrigation Monitoring"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔘 Filter node
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ToggleButtons(
              isSelected: [
                selectedNode == 'average',
                selectedNode == 'node1',
                selectedNode == 'node2',
              ],
              onPressed: (index) {
                setState(() {
                  selectedNode = ['average', 'node1', 'node2'][index];
                });
              },
              borderRadius: BorderRadius.circular(8),
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('Average'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('Node 1'),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text('Node 2'),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _buildChartSection("Flow (L/s)", flowPoints, dates),
                const SizedBox(height: 20),
                _buildChartSection("Level (cm)", levelPoints, dates),
                const SizedBox(height: 20),
                _buildChartSection("Temperature (°C)", tempPoints, dates),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartSection(
    String title,
    List<FlSpot> dataPoints, [
    List<DateTime>? dates,
  ]) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 10,
                    getDrawingHorizontalLine: (value) =>
                        FlLine(color: Colors.grey.shade300, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: true),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),

                    // 🟢 Label kiri (nilai rata-rata)
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: _getYInterval(dataPoints),
                        getTitlesWidget: (value, _) => Text(
                          value.toStringAsFixed(0),
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                    ),

                    // 🟢 Label bawah (tanggal)
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                        getTitlesWidget: (value, _) {
                          if (dates == null || value.toInt() >= dates.length) {
                            return const SizedBox.shrink();
                          }
                          final date = dates[value.toInt()];
                          return Text(
                            "${date.day}/${date.month}",
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: dataPoints,
                      isCurved: true,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.blue.withOpacity(0.3),
                            Colors.blue.withOpacity(0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      color: Colors.blueAccent,
                      barWidth: 2.5,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Menentukan interval Y-axis secara dinamis
  double _getYInterval(List<FlSpot> dataPoints) {
    if (dataPoints.isEmpty) return 10;
    final maxY = dataPoints.map((e) => e.y).reduce((a, b) => a > b ? a : b);
    final minY = dataPoints.map((e) => e.y).reduce((a, b) => a < b ? a : b);
    final range = maxY - minY;
    return (range / 5).clamp(1, 50); // interval otomatis
  }
}
