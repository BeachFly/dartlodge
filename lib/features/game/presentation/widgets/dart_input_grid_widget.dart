import 'package:material_ui/material_ui.dart';

import 'package:dart_lodge/l10n/gen/app_localizations.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_theme.dart';
import 'dot_row_widget.dart';

const _row1 = [20, 19, 18, 17, 16, 15, 14, 13, 12, 11];
const _row2 = [10, 9, 8, 7, 6, 5, 4, 3, 2, 1];

enum DartInputGridMode { fullBoard, doublesOnly, triplesOnly }

class DartInputGridWidget extends StatelessWidget {
  const DartInputGridWidget({
    required this.onSegmentTapped,
    this.enabled = true,
    this.mode = DartInputGridMode.fullBoard,
    super.key,
  });

  final void Function(String segment) onSegmentTapped;
  final bool enabled;
  final DartInputGridMode mode;

  @override
  Widget build(BuildContext context) {
    if (mode != DartInputGridMode.fullBoard) {
      return _buildMultiplierGrid(context);
    }

    final cs = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        children: [
          // Singles → Doubles → Triples (6 equal rows)
          Expanded(
            child: Column(
              children: [
                // Singles (20–11)
                Expanded(
                  child: _NumberRow(
                    numbers: _row1,
                    prefix: '',
                    dots: 0,
                    bgColor: cs.surfaceContainerHighest,
                    textColor: cs.onSurface,
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                // Singles (10–1)
                Expanded(
                  child: _NumberRow(
                    numbers: _row2,
                    prefix: '',
                    dots: 0,
                    bgColor: cs.surfaceContainerHighest,
                    textColor: cs.onSurface,
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                // Doubles (D20–D11)
                Expanded(
                  child: _NumberRow(
                    numbers: _row1,
                    prefix: 'D',
                    dots: 2,
                    bgColor: cs.surfaceContainerLow,
                    textColor: cs.onSurfaceVariant,
                    dotColor: AppTheme.boardAccent(context, darkAlpha: 0.7),
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                // Doubles (D10–D1)
                Expanded(
                  child: _NumberRow(
                    numbers: _row2,
                    prefix: 'D',
                    dots: 2,
                    bgColor: cs.surfaceContainerLow,
                    textColor: cs.onSurfaceVariant,
                    dotColor: AppTheme.boardAccent(context, darkAlpha: 0.7),
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                // Triples (T20–T11)
                Expanded(
                  child: _NumberRow(
                    numbers: _row1,
                    prefix: 'T',
                    dots: 3,
                    bgColor: cs.surfaceContainer,
                    textColor: cs.onSurfaceVariant,
                    dotColor: AppTheme.boardAccent(context, darkAlpha: 0.7),
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                // Triples (T10–T1)
                Expanded(
                  child: _NumberRow(
                    numbers: _row2,
                    prefix: 'T',
                    dots: 3,
                    bgColor: cs.surfaceContainer,
                    textColor: cs.onSurfaceVariant,
                    dotColor: AppTheme.boardAccent(context, darkAlpha: 0.7),
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
              ],
            ),
          ),
          // Special buttons row
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Miss
                Expanded(
                  flex: 2,
                  child: Semantics(
                    label: l10n.gameSegmentMiss,
                    child: InkWell(
                      onTap: enabled ? () => onSegmentTapped('MISS') : null,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      splashColor: AppTheme.kineticSplashColor,
                      highlightColor: AppTheme.kineticSplashColor,
                      child: Container(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSmall),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'MISS',
                          style: AppTextStyles.segmentButton
                              .copyWith(color: cs.onSurface),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Single Bull (25)
                Expanded(
                  flex: 3,
                  child: Semantics(
                    label: l10n.gameSegmentSingleBull,
                    child: InkWell(
                      onTap: enabled ? () => onSegmentTapped('SB') : null,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      splashColor: AppTheme.kineticSplashColor,
                      highlightColor: AppTheme.kineticSplashColor,
                      child: Container(
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSmall),
                        ),
                        alignment: Alignment.center,
                        // Fixed 48 px row: scale down at large text
                        // rather than overflow the cell.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '25',
                                style: AppTextStyles.segmentButton
                                    .copyWith(color: cs.onSurface),
                              ),
                              Text(
                                'BULL',
                                style: AppTextStyles.multiplierLabel.copyWith(
                                  color: AppTheme.boardAccent(context,
                                      darkAlpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Double Bull (50)
                Expanded(
                  flex: 3,
                  child: Semantics(
                    label: l10n.gameSegmentDoubleBull,
                    child: InkWell(
                      onTap: enabled ? () => onSegmentTapped('DB') : null,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      splashColor: AppTheme.kineticSplashColor,
                      highlightColor: AppTheme.kineticSplashColor,
                      child: Container(
                        decoration: BoxDecoration(
                          color: cs.primaryFixed,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSmall),
                        ),
                        alignment: Alignment.center,
                        // Fixed 48 px row: scale down at large text
                        // rather than overflow the cell.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '50',
                                style: AppTextStyles.segmentButton
                                    .copyWith(color: AppColors.onPrimaryFixed),
                              ),
                              Text(
                                'BULL',
                                style: AppTextStyles.multiplierLabel.copyWith(
                                  color: AppColors.onPrimaryFixed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiplierGrid(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDouble = mode == DartInputGridMode.doublesOnly;
    final prefix = isDouble ? 'D' : 'T';
    final dots = isDouble ? 2 : 3;
    final bgColor = isDouble ? cs.surfaceContainerLow : cs.surfaceContainer;
    final textColor = cs.onSurfaceVariant;
    final dotColor = AppTheme.boardAccent(context, darkAlpha: 0.7);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: _NumberRow(
                    numbers: _row1,
                    prefix: prefix,
                    dots: dots,
                    bgColor: bgColor,
                    textColor: textColor,
                    dotColor: dotColor,
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: _NumberRow(
                    numbers: _row2,
                    prefix: prefix,
                    dots: dots,
                    bgColor: bgColor,
                    textColor: textColor,
                    dotColor: dotColor,
                    onTap: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 48,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: isDouble ? 2 : 1,
                  child: _SpecialInputButton(
                    label: 'MISS',
                    semanticLabel: AppLocalizations.of(context).gameSegmentMiss,
                    segment: 'MISS',
                    bgColor: cs.surfaceContainerLowest,
                    textColor: cs.onSurface,
                    onSegmentTapped: onSegmentTapped,
                    enabled: enabled,
                  ),
                ),
                if (isDouble) ...[
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 3,
                    child: _SpecialInputButton(
                      label: '50 BULL',
                      semanticLabel:
                          AppLocalizations.of(context).gameSegmentDoubleBull,
                      segment: 'DB',
                      bgColor: cs.primaryFixed,
                      textColor: AppColors.onPrimaryFixed,
                      onSegmentTapped: onSegmentTapped,
                      enabled: enabled,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialInputButton extends StatelessWidget {
  const _SpecialInputButton({
    required this.label,
    required this.semanticLabel,
    required this.segment,
    required this.bgColor,
    required this.textColor,
    required this.onSegmentTapped,
    required this.enabled,
  });

  final String label;
  final String semanticLabel;
  final String segment;
  final Color bgColor;
  final Color textColor;
  final void Function(String) onSegmentTapped;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        onTap: enabled ? () => onSegmentTapped(segment) : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        splashColor: AppTheme.kineticSplashColor,
        highlightColor: AppTheme.kineticSplashColor,
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTextStyles.segmentButton.copyWith(color: textColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({
    required this.numbers,
    required this.prefix,
    required this.dots,
    required this.bgColor,
    required this.textColor,
    required this.onTap,
    required this.enabled,
    this.dotColor,
  });

  final List<int> numbers;
  final String prefix;
  final int dots;
  final Color bgColor;
  final Color textColor;
  final Color? dotColor;
  final void Function(String) onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final semanticLabelFor = switch (prefix) {
      '' => l10n.gameSegmentSingle,
      'D' => l10n.gameSegmentDouble,
      _ => l10n.gameSegmentTriple,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < numbers.length; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: _GridCell(
              label: '${numbers[i]}',
              prefix: prefix,
              segment: '$prefix${numbers[i]}',
              semanticLabel: semanticLabelFor(numbers[i]),
              bgColor: bgColor,
              textColor: textColor,
              dots: dots,
              dotColor: dotColor ?? textColor,
              onTap: onTap,
              enabled: enabled,
            ),
          ),
        ],
      ],
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.label,
    required this.prefix,
    required this.segment,
    required this.semanticLabel,
    required this.bgColor,
    required this.textColor,
    required this.dots,
    required this.dotColor,
    required this.onTap,
    required this.enabled,
  });

  final String label;

  /// '' for singles, 'D' / 'T' for doubles / triples: the same notation
  /// as the checkout route, the dart chips and the history.
  final String prefix;
  final String segment;
  final String semanticLabel;
  final Color bgColor;
  final Color textColor;
  final int dots;
  final Color dotColor;
  final void Function(String) onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: InkWell(
        onTap: enabled ? () => onTap(segment) : null,
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        splashColor: AppTheme.kineticSplashColor,
        highlightColor: AppTheme.kineticSplashColor,
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          ),
          alignment: Alignment.center,
          // Ten cells per row are narrow, so at large text the label + dots
          // scale down together on one line instead of stacking "19" as
          // "1" / "9".
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    if (prefix.isNotEmpty)
                      // Visual only: the cell's Semantics label already
                      // says "Double 12" / "Triple 19", and the e2e suite
                      // selects keys by that name ("Triple 20 20").
                      ExcludeSemantics(
                        child: Text(
                          prefix,
                          style: AppTextStyles.multiplierLabel.copyWith(
                            color: dotColor,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    Text(
                      label,
                      style: AppTextStyles.segmentButton
                          .copyWith(color: textColor),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ),
                if (dots > 0) ...[
                  const SizedBox(height: 4),
                  DotRow(count: dots, color: dotColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
