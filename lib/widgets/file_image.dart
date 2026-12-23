import 'package:flutter/widgets.dart';

import 'file_image_stub.dart' if (dart.library.io) 'file_image_io.dart';

/// Shows a local image file. On the web build (used only for screenshots) there
/// are no local files, so a neutral placeholder is shown instead.
Widget fileImage(String path, {BoxFit fit = BoxFit.cover, Widget? fallback}) =>
    buildFileImage(path, fit: fit, fallback: fallback);
