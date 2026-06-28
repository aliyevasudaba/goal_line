typedef JsonMap = Map<String, dynamic>;

String readString(
  JsonMap json,
  String key, {
  String fallback = '',
}) {
  final value = json[key];

  if (value is String && value.trim().isNotEmpty) {
    return value;
  }

  return fallback;
}

String? readNullableString(JsonMap json, String key) {
  final value = json[key];

  if (value is String && value.trim().isNotEmpty) {
    return value;
  }

  return null;
}

int readInt(
  JsonMap json,
  String key, {
  int fallback = 0,
}) {
  final value = json[key];

  if (value is int) return value;
  if (value is double) return value.toInt();

  return fallback;
}

JsonMap readMap(JsonMap json, String key) {
  final value = json[key];

  if (value is JsonMap) {
    return value;
  }

  return const <String, dynamic>{};
}

List<JsonMap> readJsonList(JsonMap json, String key) {
  final value = json[key];

  if (value is! List) {
    return const <JsonMap>[];
  }

  return value.whereType<JsonMap>().toList();
}

DateTime? readDateTime(JsonMap json, String key) {
  final value = json[key];

  if (value is! String) return null;

  return DateTime.tryParse(value);
}