import 'package:firebase_database/firebase_database.dart';
import 'package:irigasi_app/data/models/log_data.dart';
import 'package:irigasi_app/data/models/node_data.dart';

class FirebaseService {
  final DatabaseReference db = FirebaseDatabase.instance.ref();

  // 🔹 Realtime node tunggal
  Stream<NodeData> getRealtimeNode(String node) {
    return db.child(node).onValue.map((event) {
      final data = event.snapshot.value;
      if (data == null || data is! Map) {
        return NodeData(flow: 0, level: 0, temp: 0);
      }
      return NodeData.fromMap(Map<String, dynamic>.from(data));
    });
  }

  // 🔹 Stream semua log (aman dan urut)
  Stream<List<LogData>> getLogs() {
    return db.child("log").onValue.map((event) {
      final logs = <LogData>[];
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data != null) {
        data.forEach((key, value) {
          // pastikan key dibaca sebagai String
          final keyStr = key.toString();
          logs.add(LogData.fromMap(keyStr, Map<String, dynamic>.from(value)));
        });

        // urutkan berdasarkan timestamp (descending)
        logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }

      return logs;
    });
  }
}
