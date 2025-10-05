import 'package:flutter/material.dart';
import '../../../data/models/log_data.dart';

class LogTable extends StatelessWidget {
  final List<LogData> logs;

  const LogTable({super.key, required this.logs});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text("Tanggal")),
          DataColumn(label: Text("Flow")),
          DataColumn(label: Text("Level")),
          DataColumn(label: Text("Temp")),
        ],
        rows: logs.map((log) {
          return DataRow(cells: [
            DataCell(Text(log.timestamp.toString())),
            DataCell(Text(log.average.flow.toStringAsFixed(2))),
            DataCell(Text(log.average.level.toStringAsFixed(2))),
            DataCell(Text(log.average.temp.toStringAsFixed(2))),
          ]);
        }).toList(),
      ),
    );
  }
}
