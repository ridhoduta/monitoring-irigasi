import 'package:flutter/material.dart';
import 'package:irigasi_app/core/service/firebase_service.dart';
import 'package:irigasi_app/data/models/daily_log_detail_screen.dart';
import '../../../data/models/node_data.dart';
import '../../../data/models/log_data.dart';
// import '../widgets/log_table.dart'; // LogTable tidak digunakan

class Node2Screen extends StatelessWidget {
  const Node2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    const String currentNodeName = "Node 2"; 

    return Scaffold(
      appBar: AppBar(title: const Text("Node 2 - Average per Day")),
      body: Column(
        children: [
          // Realtime Node2
          StreamBuilder<NodeData>(
            stream: firebaseService.getRealtimeNode("node2"),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Center(child: Text("Error: ${snapshot.error}")),
                );
              }

              final node = snapshot.data ?? NodeData(flow: 0, level: 0, temp: 0);

              return Card(
                margin: const EdgeInsets.all(12),
                elevation: 4,
                child: ListTile(
                  title: const Text(
                    "Realtime Node 2",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                      "Flow: ${node.flow.toStringAsFixed(2)}\nLevel: ${node.level.toStringAsFixed(2)}\nTemp: ${node.temp.toStringAsFixed(2)}°C"),
                ),
              );
            },
          ),

          const Divider(),

          // 🔹 Log per hari (rata-rata Node 2)
          Expanded(
            child: StreamBuilder<List<LogData>>(
              stream: firebaseService.getLogs(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final logs = snapshot.data!;

                // Logika Pengelompokan dan Perhitungan Rata-rata (Tetap Sama)
                final groupedLogs = <String, List<LogData>>{}; 
                final groupedNodeData = <String, List<NodeData>>{}; 

                for (var log in logs) {
                  final date =
                      "${log.timestamp.year}-${log.timestamp.month.toString().padLeft(2, '0')}-${log.timestamp.day.toString().padLeft(2, '0')}";
                  
                  groupedLogs.putIfAbsent(date, () => []);
                  groupedLogs[date]!.add(log);
                  groupedNodeData.putIfAbsent(date, () => []);
                  groupedNodeData[date]!.add(log.node1);
                }

                final dailyAvg = groupedNodeData.entries.map((entry) {
                  final data = entry.value;
                  final avgFlow = data.map((n) => n.flow).reduce((a, b) => a + b) / data.length;
                  final avgLevel = data.map((n) => n.level).reduce((a, b) => a + b) / data.length;
                  final avgTemp = data.map((n) => n.temp).reduce((a, b) => a + b) / data.length;
                  
                  return {
                    'date': entry.key,
                    'flow': avgFlow.round(),
                    'level': avgLevel.round(),
                    'temp': avgTemp.round(),
                  };
                }).toList();

                dailyAvg.sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));

                // 🔥 PERUBAHAN UTAMA: Menghapus Padding Widget
                return SingleChildScrollView(
                  // child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text("Tanggal")),
                        DataColumn(label: Text("Flow (avg)")),
                        DataColumn(label: Text("Level (avg)")),
                        DataColumn(label: Text("Temp (avg)")),
                        DataColumn(label: Text("Detail")), 
                      ],
                      rows: dailyAvg.map((e) {
                        final date = e['date'] as String;
                        final logsForDate = groupedLogs[date]!;
                        
                        return DataRow(
                          cells: [
                            DataCell(Text(date)),
                            DataCell(Text(e['flow'].toString())),
                            DataCell(Text(e['level'].toString())),
                            DataCell(Text("${e['temp']}°C")),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.remove_red_eye_outlined, color: Colors.blue),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => DailyLogDetailScreen(
                                        date: date,
                                        dailyLogs: logsForDate,
                                        nodeName: currentNodeName,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}