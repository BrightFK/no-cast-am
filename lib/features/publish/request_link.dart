import 'dart:convert';

import '../studio/models/request_draft.dart';

String encodeRequestCode(RequestDraft draft) {
  final jsonText = jsonEncode(draft.toJson());
  final bytes = utf8.encode(jsonText);
  return base64Url.encode(bytes).replaceAll('=', '');
}

RequestDraft? decodeRequestCode(String code) {
  try {
    var clean = code.trim().replaceAll('-', '+').replaceAll('_', '/');
    while (clean.length % 4 != 0) {
      clean += '=';
    }
    final bytes = base64.decode(clean);
    final jsonText = utf8.decode(bytes);
    final map = jsonDecode(jsonText) as Map<String, dynamic>;
    return RequestDraft.fromJson(map);
  } catch (_) {
    return null;
  }
}

String buildRequestLink(RequestDraft draft) {
  final code = encodeRequestCode(draft);
  return '${Uri.base.origin}/#/r?d=$code';
}
