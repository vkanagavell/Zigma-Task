int toInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v') ?? fallback;
}

int? toIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('$v');
}

String? toStr(dynamic v) => v?.toString();

Map<String, dynamic> toMap(dynamic v) => Map<String, dynamic>.from(v as Map);

List<T> toList<T>(dynamic raw, T Function(Map<String, dynamic>) parse) {
  if (raw is! List) return <T>[];
  return raw.map((e) => parse(toMap(e))).toList();
}

Map<String, int> countMap(dynamic v) {
  final out = <String, int>{};
  if (v is Map) {
    v.forEach((k, val) => out['$k'] = toInt(val));
  }
  return out;
}
