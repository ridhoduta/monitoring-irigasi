import 'package:irigasi_app/data/models/node_data.dart';

class LogData {
  final DateTime timestamp;
  final NodeData average;
  final NodeData node1;
  final NodeData node2;

  LogData({
    required this.timestamp,
    required this.average,
    required this.node1,
    required this.node2,
  });

  factory LogData.fromMap(String key, Map<dynamic, dynamic> map) {
    return LogData(
      timestamp: DateTime.parse("${key.substring(0, 4)}-${key.substring(4, 6)}-${key.substring(6, 8)} ${key.substring(8, 10)}:${key.substring(10, 12)}:${key.substring(12, 14)}"),
      average: NodeData.fromMap(map['average']),
      node1: NodeData.fromMap(map['node1']),
      node2: NodeData.fromMap(map['node2']),
    );
  }
}
