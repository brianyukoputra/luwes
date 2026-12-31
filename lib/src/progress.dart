import 'dart:async';

import 'package:flutter/widgets.dart';

import 'button.dart';
import 'scope.dart';
import 'stripes.dart';
import 'tokens.dart';

/// Shows work in progress in a way that fits how long it has taken.
///
/// * Under 1 second it shows nothing, because a flash of a bar only distracts.
/// * After that, a striped bar. The stripes move back and slow down, which
///   makes the wait feel 11% shorter (Harrison, Yeo & Hudson 2010,
///   https://doi.org/10.1145/1753326.1753556).
/// * After 10 seconds, also a percentage and a way to cancel.
///
/// The limits come from Nielsen (1993). Time starts when the widget appears.
class LProgress extends StatefulWidget {
  /// Creates a progress bar. Leave [value] out when the length is unknown.
  const LProgress({super.key, required this.label, this.value, this.onCancel});

  /// What is going on, such as "Uploading 12 photos".
  final String label;

  /// Progress from 0 to 1.
  final double? value;

  /// Stops the work.
  final VoidCallback? onCancel;

  @override
  State<LProgress> createState() => _LProgressState();
}

class _LProgressState extends State<LProgress> {
  late final Timer _quiet, _long;
  bool _visible = false, _slow = false;

  @override
  void initState() {
    super.initState();
    _quiet = Timer(LTiming.quiet, () => setState(() => _visible = true));
    _long = Timer(LTiming.long, () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _quiet.cancel();
    _long.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    final colors = theme.colors;
    final value = widget.value;
    final style = theme.type.label.copyWith(
      color: colors.ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Visibility.maintain(
      visible: _visible,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: LSpace.s2,
        children: [
          Semantics(
            container: true,
            label: widget.label,
            value: value == null ? null : percent(value),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LSpace.s2,
                children: [
                  Row(
                    spacing: LSpace.s3,
                    children: [
                      Expanded(child: Text(widget.label, style: style)),
                      if (_slow && value != null)
                        Text(percent(value), style: style),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: SizedBox(
                      height: 14,
                      child: ColoredBox(
                        color: colors.surfaceSunken,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: StripeFill(
                            value: value,
                            color: colors.action,
                            stripe: Color.lerp(
                              colors.action,
                              colors.surfaceSunken,
                              0.3,
                            )!,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_slow && widget.onCancel != null)
            Align(
              alignment: Luwes.handOf(context) == LHand.right
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: LButton.quiet(
                label: Luwes.stringsOf(context).cancel,
                onPressed: widget.onCancel,
              ),
            ),
        ],
      ),
    );
  }
}

/// Gray rows in the shape of a list that is loading.
///
/// It is here for lists whose shape is known. It is not a default: a study
/// that compared skeleton screens with spinners found no significant
/// difference (Mejtoft, Långström & Söderström 2018,
/// https://doi.org/10.1145/3232078.3232086).
class LSkeleton extends StatelessWidget {
  /// Creates a loading list.
  const LSkeleton({super.key, required this.label, this.rows = 4});

  /// Read by screen readers, such as "Loading invoices".
  final String label;

  /// How many rows there are.
  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    Widget block(double width, double height, [double corner = 6]) => SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceSunken,
          borderRadius: BorderRadius.circular(corner),
        ),
      ),
    );
    return Semantics(
      label: label,
      container: true,
      child: ClipRRect(
        borderRadius: Luwes.cornersOf(context),
        child: ColoredBox(
          color: colors.surfaceRaised,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < rows; i++)
                SizedBox(
                  height: LTarget.edge,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: LSpace.s4),
                    child: Row(
                      spacing: LSpace.s3,
                      children: [
                        block(44, 44, 14),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: LSpace.s2,
                            children: [
                              block(i.isEven ? 150 : 120, 14),
                              block(i.isEven ? 90 : 110, 12),
                            ],
                          ),
                        ),
                        block(56, 14),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
