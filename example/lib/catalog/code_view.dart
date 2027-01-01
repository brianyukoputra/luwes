import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../copy.dart';

/// Dart code on a card, with a button to copy it.
class CodeView extends StatefulWidget {
  const CodeView(this.code, {super.key});

  final String code;

  @override
  State<CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends State<CodeView> {
  bool _refused = false;

  Future<void> _copy() async {
    final copied = await copy(widget.code);
    if (mounted) setState(() => _refused = !copied);
  }

  static final RegExp _pieces = RegExp(
    r"(?<text>'(?:\\.|[^'\\])*')"
    r'|(?<name>\b[a-z]\w*(?=:))'
    r'|(?<type>\b(?:L[A-Z]|[A-Z])\w*)',
  );

  /// Colors texts and types, and quiets the names of parameters.
  TextSpan _color(LColors colors) {
    final code = widget.code;
    final spans = <TextSpan>[];
    var at = 0;
    for (final match in _pieces.allMatches(code)) {
      spans
        ..add(TextSpan(text: code.substring(at, match.start)))
        ..add(
          TextSpan(
            text: match[0],
            style: TextStyle(
              color: match.namedGroup('text') != null
                  ? colors.success
                  : match.namedGroup('type') != null
                  ? colors.focus
                  : colors.inkMuted,
            ),
          ),
        );
      at = match.end;
    }
    return TextSpan(
      children: [
        ...spans,
        TextSpan(text: code.substring(at)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Luwes.of(context).colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LSpace.s2,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceRaised,
            borderRadius: Luwes.cornersOf(context),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(LSpace.s4),
            child: Text.rich(
              _color(colors),
              softWrap: false,
              style: TextStyle(
                fontFamily: 'JetBrains Mono',
                fontSize: 14,
                height: 1.55,
                color: colors.ink,
                fontFeatures: const [FontFeature.disable('liga')],
              ),
            ),
          ),
        ),
        LButton.quiet(
          label: 'Copy code',
          icon: LIcons.copy,
          doneLabel: _refused ? null : 'Copied',
          expand: true,
          onPressed: _copy,
        ),
        if (_refused)
          const LNotice(
            message: 'This browser did not let the page copy the code.',
            tone: LTone.warning,
          ),
      ],
    );
  }
}
