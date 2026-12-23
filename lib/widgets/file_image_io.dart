import 'dart:io';

import 'package:flutter/widgets.dart';

Widget buildFileImage(String path,
    {BoxFit fit = BoxFit.cover, Widget? fallback}) {
  return Image.file(
    File(path),
    fit: fit,
    errorBuilder: (BuildContext c, Object e, StackTrace? s) =>
        fallback ?? const SizedBox.shrink(),
  );
}
