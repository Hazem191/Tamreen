import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../i18n.dart';
import '../store.dart';
import '../theme.dart';

class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) {
    final StoreScope? scope =
        context.dependOnInheritedWidgetOfExactType<StoreScope>();
    return scope?.notifier ?? AppStore.instance;
  }
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;

Color lineColor(BuildContext c) => isDark(c) ? C.line : C.paperLine;
Color dimColor(BuildContext c) => isDark(c) ? C.textDim : C.paperDim;
Color cardColor(BuildContext c) => isDark(c) ? C.ink2 : C.paper2;
Color deepColor(BuildContext c) => isDark(c) ? C.ink3 : const Color(0xFFF0F1F3);

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.radius = 18,
    this.border = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final Widget body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? cardColor(context),
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: lineColor(context)) : null,
      ),
      child: child,
    );
    if (onTap == null) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: body,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
            ),
          ),
          if (action != null)
            InkWell(
              onTap: onAction,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Text(
                  action!,
                  style: const TextStyle(
                    color: C.orange,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color, this.background});

  final String text;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? dimColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background ?? c.withOpacity(isDark(context) ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c),
      ),
    );
  }
}

class GroupChip extends StatelessWidget {
  const GroupChip(this.group, {super.key, this.compact = false});

  final String group;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color c = C.groupColor(group);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? 7 : 9, vertical: compact ? 3 : 4),
      decoration: BoxDecoration(
        color: c.withOpacity(isDark(context) ? 0.16 : 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            I18n.group(group),
            style: TextStyle(
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w600,
              color: c,
            ),
          ),
        ],
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.icon,
    this.color,
  });

  final String label;
  final String value;
  final String? sub;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color c = color ?? C.orange;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(13, 13, 13, 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 15, color: c),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: dimColor(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 19, fontWeight: FontWeight.w700, height: 1.1),
          ),
          if (sub != null) ...<Widget>[
            const SizedBox(height: 3),
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10.5, color: dimColor(context)),
            ),
          ],
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
      child: Column(
        children: <Widget>[
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: C.orange.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: C.orange, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600),
          ),
          if (text != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              text!,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.5, color: dimColor(context)),
            ),
          ],
          if (action != null) ...<Widget>[
            const SizedBox(height: 16),
            action!,
          ],
        ],
      ),
    );
  }
}

/// A soft gradient hero block, used for the day's workout and summary cards.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFF4661F), Color(0xFFC94A0D)],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: C.orange.withOpacity(0.26),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ------------------------------------------------------------------- charts

class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.values,
    this.labels = const <String>[],
    this.height = 140,
    this.color = C.orange,
    this.fill = true,
    this.showDots = true,
    this.valueFormat,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color color;
  final bool fill;
  final bool showDots;
  final String Function(double)? valueFormat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LinePainter(
              values: values,
              color: color,
              grid: lineColor(context),
              fill: fill,
              showDots: showDots,
              labelColor: dimColor(context),
              valueFormat: valueFormat,
            ),
          ),
        ),
        if (labels.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: List<Widget>.generate(labels.length, (int i) {
              return Expanded(
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: dimColor(context)),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.values,
    required this.color,
    required this.grid,
    required this.fill,
    required this.showDots,
    required this.labelColor,
    this.valueFormat,
  });

  final List<double> values;
  final Color color;
  final Color grid;
  final bool fill;
  final bool showDots;
  final Color labelColor;
  final String Function(double)? valueFormat;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final double maxV = values.reduce(math.max);
    final double minV = values.reduce(math.min);
    final double pad = 16;
    final double top = 10;
    final double bottom = size.height - 12;
    final double range = (maxV - minV).abs() < 0.0001 ? 1 : (maxV - minV);

    final Paint gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (int i = 0; i <= 3; i++) {
      final double y = top + (bottom - top) * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final List<Offset> pts = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final double x = values.length == 1
          ? size.width / 2
          : pad + (size.width - pad * 2) * i / (values.length - 1);
      final double y = bottom - ((values[i] - minV) / range) * (bottom - top);
      pts.add(Offset(x, y));
    }

    final Path path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      final Offset prev = pts[i - 1];
      final Offset cur = pts[i];
      final double cx = (prev.dx + cur.dx) / 2;
      path.cubicTo(cx, prev.dy, cx, cur.dy, cur.dx, cur.dy);
    }

    if (fill) {
      final Path area = Path.from(path)
        ..lineTo(pts.last.dx, size.height)
        ..lineTo(pts.first.dx, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, top),
            Offset(0, size.height),
            <Color>[color.withOpacity(0.30), color.withOpacity(0.02)],
          ),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (showDots) {
      for (final Offset p in pts) {
        canvas.drawCircle(p, 4.2, Paint()..color = color);
        canvas.drawCircle(p, 2.1, Paint()..color = Colors.white);
      }
    }

    if (valueFormat != null && pts.isNotEmpty) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: valueFormat!(values.last),
          style: TextStyle(color: labelColor, fontSize: 10, fontFamily: 'PlexAr'),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(pts.last.dx - tp.width - 2, pts.last.dy - 18));
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.values != values || old.color != color || old.grid != grid;
}

class BarsChart extends StatelessWidget {
  const BarsChart({
    super.key,
    required this.values,
    this.labels = const <String>[],
    this.height = 130,
    this.color = C.orange,
    this.highlightLast = true,
  });

  final List<double> values;
  final List<String> labels;
  final double height;
  final Color color;
  final bool highlightLast;

  @override
  Widget build(BuildContext context) {
    final double maxV = values.isEmpty ? 0 : values.reduce(math.max);
    return Column(
      children: <Widget>[
        SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List<Widget>.generate(values.length, (int i) {
              final bool last = highlightLast && i == values.length - 1;
              final double h = maxV <= 0 ? 4 : (values[i] / maxV) * (height - 8);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      Container(
                        height: h.clamp(4.0, height),
                        decoration: BoxDecoration(
                          color: last ? color : color.withOpacity(isDark(context) ? 0.30 : 0.22),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        if (labels.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: List<Widget>.generate(labels.length, (int i) {
              return Expanded(
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: dimColor(context)),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class RingProgress extends StatelessWidget {
  const RingProgress({
    super.key,
    required this.value,
    this.size = 78,
    this.stroke = 9,
    this.color = C.orange,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          value: value.clamp(0.0, 1.0),
          color: color,
          track: lineColor(context),
          stroke: stroke,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Offset c = r.center;
    final double radius = (math.min(size.width, size.height) - stroke) / 2;
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawCircle(c, radius, base);
    if (value <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: radius),
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.sweep(
          c,
          <Color>[color.withOpacity(0.65), color],
          <double>[0, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.color != color;
}

/// Horizontal proportion bar used for muscle-group distribution.
class DistRow extends StatelessWidget {
  const DistRow({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double f = max <= 0 ? 0 : value / max;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 74,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.5, color: dimColor(context)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Stack(
                children: <Widget>[
                  Container(height: 8, color: deepColor(context)),
                  FractionallySizedBox(
                    widthFactor: f.clamp(0.02, 1.0),
                    child: Container(height: 8, color: color),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 26,
            child: Text(
              '$value',
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

Future<T?> showAppSheet<T>(BuildContext context, Widget child) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext c) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: isDark(c) ? C.ink2 : C.paper2,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(top: false, child: child),
        ),
      );
    },
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key, this.sub, this.trailing});

  final String text;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        children: <Widget>[
          Center(
            child: Container(
              width: 38,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: lineColor(context),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      text,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    if (sub != null) ...<Widget>[
                      const SizedBox(height: 3),
                      Text(
                        sub!,
                        style: TextStyle(fontSize: 12.5, color: dimColor(context)),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ],
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: dimColor(context),
        ),
      ),
    );
  }
}

/// Numbers with a symbol between them ("75 × 12", "1 / 3") must not be
/// reordered by the Arabic bidi algorithm, so they are laid out left to right.
class Ltr extends StatelessWidget {
  const Ltr(this.text, {super.key, this.style, this.textAlign = TextAlign.start});

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        textAlign: textAlign,
        style: style ?? DefaultTextStyle.of(context).style,
      ),
    );
  }
}
