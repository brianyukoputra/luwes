import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

/// Every icon with its name.
class IconsScreen extends StatelessWidget {
  const IconsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return LScreen(
      title: 'LIcons',
      header: Text(
        '${LIcons.all.length} line icons. Press one to copy its name.',
        style: theme.type.body.copyWith(color: theme.colors.inkMuted),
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
                      onPressed: () => Clipboard.setData(
                        ClipboardData(text: 'LIcons.$name'),
                      ),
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
