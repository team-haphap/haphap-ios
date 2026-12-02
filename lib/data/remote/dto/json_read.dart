/// 서버 응답에서 값이 빠지거나 타입이 달라도 화면이 깨지지 않도록
/// 기본값으로 읽는 도우미.
int readInt(Object? value, [int fallback = 0]) =>
    value is num ? value.toInt() : fallback;

String readString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

String? readNullableString(Object? value) => value is String ? value : null;

bool readBool(Object? value, [bool fallback = false]) =>
    value is bool ? value : fallback;

List<Map<String, dynamic>> readObjectList(Object? value) =>
    value is List ? value.whereType<Map<String, dynamic>>().toList() : const [];

List<int> readIntList(Object? value) => value is List
    ? value.whereType<num>().map((e) => e.toInt()).toList()
    : const [];

List<String> readStringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : const [];

Map<String, dynamic> readObject(Object? value) =>
    value is Map<String, dynamic> ? value : const {};
