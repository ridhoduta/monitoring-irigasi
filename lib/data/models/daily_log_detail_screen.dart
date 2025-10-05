import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import '../../../data/models/log_data.dart';

class DailyLogDetailScreen extends StatefulWidget {
  final String date;
  final List<LogData> dailyLogs;
  final String nodeName;

  const DailyLogDetailScreen({
    super.key,
    required this.date,
    required this.dailyLogs,
    required this.nodeName,
  });

  @override
  State<DailyLogDetailScreen> createState() => _DailyLogDetailScreenState();
}

class _DailyLogDetailScreenState extends State<DailyLogDetailScreen> {
  late List<LogData> logs;

  @override
  void initState() {
    super.initState();
    logs = widget.dailyLogs;
  }

  Future<void> exportCsv() async {
    if (logs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Tidak ada data untuk diexport.")),
      );
      return;
    }

    List<List<String>> rows = [
      ["Waktu", "Flow", "Level", "Temp"],
    ];

    for (var log in logs) {
      final nodeData = widget.nodeName == "Node 1" ? log.node1 : log.node2;
      final time =
          "${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}";

      rows.add([
        time,
        nodeData.flow.toStringAsFixed(2),
        nodeData.level.toStringAsFixed(2),
        nodeData.temp.toStringAsFixed(1),
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);

    try {
      final directory = await getTemporaryDirectory();
      final path = "${directory.path}/log_${widget.nodeName}_${widget.date}.csv";
      final file = File(path);
      await file.writeAsString(csvData);

      await Share.shareXFiles(
        [XFile(path)],
        text: 'CSV Log ${widget.nodeName} - ${widget.date}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal export CSV: $e")),
      );
    }
  }

  Future<void> refreshLogs() async {
    await Future.delayed(const Duration(seconds: 1)); // simulasi delay
    setState(() {
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data diperbarui")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail Log ${widget.nodeName} - ${widget.date}"),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: "Export CSV",
            onPressed: exportCsv,
          ),
        ],
      ),
      body: logs.isEmpty
          ? const Center(
              child: Text(
                "Tidak ada log pada hari ini.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : RefreshIndicator(
              onRefresh: refreshLogs,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                scrollDirection: Axis.vertical,
                child: Center(
                  child: Card(
                    elevation: 3,
                    margin: const EdgeInsets.all(12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columnSpacing: 24,
                        headingTextStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                        dataTextStyle: const TextStyle(
                          color: Colors.black87,
                        ),
                        columns: const [
                          DataColumn(
                              label: Text("Waktu",
                                  style: TextStyle(fontStyle: FontStyle.italic))),
                          DataColumn(label: Text("Flow")),
                          DataColumn(label: Text("Level")),
                          DataColumn(label: Text("Temp")),
                        ],
                        rows: List.generate(logs.length, (index) {
                          final log = logs[index];
                          final nodeData =
                              widget.nodeName == "Node 1" ? log.node1 : log.node2;
                          final time =
                              "${log.timestamp.hour.toString().padLeft(2, '0')}:${log.timestamp.minute.toString().padLeft(2, '0')}:${log.timestamp.second.toString().padLeft(2, '0')}";

                          return DataRow(
                            cells: [
                              DataCell(Text(time)),
                              DataCell(Text(nodeData.flow.toStringAsFixed(2))),
                              DataCell(Text(nodeData.level.toStringAsFixed(2))),
                              DataCell(Text("${nodeData.temp.toStringAsFixed(1)}°C")),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
