import 'package:flutter/material.dart';
import 'package:dart_lodge/core/utils/app_theme.dart';
import 'package:dart_lodge/core/utils/app_spacing.dart';
import 'package:dart_lodge/core/utils/app_text_styles.dart';
import 'package:dart_lodge/l10n/gen/app_localizations.dart';

/// App-wide top header row: logo (or a page [title]), optional back button,
/// and trailing action slot.
///
/// Rendered inline as the first child of a page body (Scaffold → SafeArea →
/// scrollable/Column → AppHeader). Not a Scaffold.appBar — pages add SafeArea
/// at the body level so the header inherits the scaffold background and
/// horizontal padding from the parent scrollable.
///
/// [title] — when non-null, the header shows this page title (in `onSurface`)
/// instead of the brand logo, so sub-pages like Statistics read as titled
/// destinations consistent with Players/History (#599).
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.title,
  });

  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accent = AppTheme.accentForeground(context);
    final isTitled = title != null;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.space4,
        bottom: AppSpacing.space1,
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: Icon(
                Icons.arrow_back,
                semanticLabel: AppLocalizations.of(context).commonBack,
              ),
              color: cs.onSurface,
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          Expanded(
            child: isTitled
                ? Text(
                    title!,
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: cs.onSurface,
                      letterSpacing: 1.5,
                    ),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: CustomPaint(
                            size: const Size(36, 30),
                            painter: _DoubleBullMarkPainter(
                              first: accent,
                              second: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text.rich(
                          semanticsLabel: 'Double Bull',
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'DOUBLE ',
                                style: TextStyle(color: accent),
                              ),
                              TextSpan(
                                text: 'BULL',
                                style: TextStyle(color: cs.onSurface),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          softWrap: false,
                          style: AppTextStyles.headlineMedium.copyWith(
                            fontSize: 30,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _DoubleBullMarkPainter extends CustomPainter {
  const _DoubleBullMarkPainter({
    required this.first,
    required this.second,
  });

  final Color first;
  final Color second;

  @override
  void paint(Canvas canvas, Size size) {
    _paintHead(canvas, size, size.width * 0.28, first);
    _paintHead(canvas, size, size.width * 0.72, second);
  }

  void _paintHead(Canvas canvas, Size size, double centerX, Color color) {
    final scale = size.height / 30;
    canvas.save();
    canvas.scale(scale);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final detail = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final head = Path()
      ..moveTo(centerX - 4, 8)
      ..cubicTo(centerX - 7, 5, centerX - 10, 1, centerX - 10, 2)
      ..lineTo(centerX - 8, 9)
      ..lineTo(centerX - 6, 11)
      ..lineTo(centerX - 7, 15)
      ..quadraticBezierTo(centerX - 6, 22, centerX, 26)
      ..quadraticBezierTo(centerX + 6, 22, centerX + 7, 15)
      ..lineTo(centerX + 6, 11)
      ..lineTo(centerX + 8, 9)
      ..lineTo(centerX + 10, 2)
      ..cubicTo(centerX + 10, 1, centerX + 7, 5, centerX + 4, 8);
    canvas.drawPath(head, stroke);
    canvas.drawCircle(Offset(centerX - 2, 15), 0.9, detail);
    canvas.drawCircle(Offset(centerX + 2, 15), 0.9, detail);
    canvas.drawLine(
      Offset(centerX - 2.5, 21),
      Offset(centerX + 2.5, 21),
      stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DoubleBullMarkPainter oldDelegate) =>
      first != oldDelegate.first || second != oldDelegate.second;
}
