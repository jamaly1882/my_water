// ============================================================
// open_link_web.dart — فتح الرابط في تبويب جديد (الويب)
// ============================================================

// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get jsWindow;

/// يفتح [url] في تبويب جديد.
///
/// تعود `true` إذا قبل المتصفح فتح التبويب. إذا منعه مانع النوافذ
/// المنبثقة أو لم تكن الدالة موجودة، تعود `false` لينسخ المستدعي
/// الرابط إلى الحافظة.
bool openUrlPlatform(String url) {
  try {
    final JSAny? opened = jsWindow.callMethod(
      'open'.toJS,
      url.toJS,
      '_blank'.toJS,
    );

    return opened != null;
  } catch (_) {
    return false;
  }
}
