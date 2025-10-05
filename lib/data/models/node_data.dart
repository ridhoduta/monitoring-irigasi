class NodeData {
  final double flow;
  final double level;
  final double temp;

  NodeData({required this.flow, required this.level, required this.temp});

  factory NodeData.fromMap(Map<dynamic, dynamic> map) {
    return NodeData(
      flow: (map['flow'] ?? 0).toDouble(),
      level: (map['level'] ?? 0).toDouble(),
      temp: (map['temp'] ?? 0).toDouble(),
    );
  }
}
