// import 'package:irigasi_app/core/service/firebase_service.dart';
// import 'package:irigasi_app/data/models/log_entry.dart';
// import 'package:irigasi_app/data/models/node_data.dart';


// class IrrigationRepository {
//   final FirebaseService service;

//   IrrigationRepository(this.service);

//   Stream<NodeData?> getRealtimeNode(String node) {
//     return service.streamRealtime(node).map((map) {
//       if (map == null) return null;
//       return NodeData.fromMap(map);
//     });
//   }

//   Stream<List<LogEntry>> getLogs(String node) {
//     return service.streamRealtime("log").map((map) {
//       if (map == null) return [];
//       final logs = <LogEntry>[];
//       map.forEach((key, value) {
//         if (value[node] != null) {
//           logs.add(LogEntry.fromMap(key, value[node]));
//         }
//       });
//       return logs;
//     });
//   }
// }
