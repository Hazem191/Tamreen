import 'package:flutter/widgets.dart';

Widget buildFileImage(String path,
        {BoxFit fit = BoxFit.cover, Widget? fallback}) =>
    fallback ?? const SizedBox.shrink();
