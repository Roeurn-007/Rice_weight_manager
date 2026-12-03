import 'dart:js_interop';

@JS('window.open')
external JSAny? _windowOpen(String url, String target);

@JS('window.location.assign')
external void _locationAssign(String url);

@JS('navigator.share')
external JSAny? get _navigatorShareFn;

@JS('navigator.share')
external JSPromise<JSAny?> _navigatorShare(JSAny data);

@JS('JSON.parse')
external JSAny _jsonParse(JSString json);

bool openWebUrl(String url) {
  _windowOpen(url, '_blank');
  return true;
}

void navigateWebBackToWebsite() {
  _locationAssign('../');
}

Future<bool> shareWebText(String title, String text) async {
  try {
    if (_navigatorShareFn != null) {
      final payload = _jsonParse(
        '{"title":${_escapeJson(title)},"text":${_escapeJson(text)}}'.toJS,
      );
      await _navigatorShare(payload).toDart;
      return true;
    }
  } catch (_) {
    // Fall back to clipboard in AppSettingsService when Web Share is unavailable or cancelled.
  }
  return false;
}

String _escapeJson(String s) {
  final escaped = s
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t');
  return '"$escaped"';
}
