import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import '../copy.dart';

/// Every icon with its name.
class IconsScreen extends StatefulWidget {
  const IconsScreen({super.key});

  @override
  State<IconsScreen> createState() => _IconsScreenState();
}

class _IconsScreenState extends State<IconsScreen> {
  String _said = '${LIcons.all.length} line icons. Press one to copy its name.';

  Future<void> _press(String name) async {
    final copied = await copy('LIcons.$name');
    if (!mounted) return;
    setState(() => _said = copied ? 'Copied LIcons.$name' : 'LIcons.$name');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return LScreen(
      title: 'LIcons',
      header: Semantics(
        liveRegion: true,
        child: Text(
          _said,
          style: theme.type.body.copyWith(color: theme.colors.inkMuted),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s6),
        child: Wrap(
          spacing: LSpace.s1,
          runSpacing: LSpace.s3,
          children: [
            for (final MapEntry(key: name, value: icon) in LIcons.all.entries)
              SizedBox(
                width: 86,
                child: Column(
                  children: [
                    LIconButton(
                      icon: icon,
                      label: name,
                      onPressed: () => _press(name),
                    ),
                    ExcludeSemantics(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.type.tab.copyWith(
                          color: theme.colors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
