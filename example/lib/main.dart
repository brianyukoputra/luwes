import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'catalog/catalog_screen.dart';
import 'settings.dart';

void main() => runApp(const ExampleApp());

/// The catalog of components, with a small invoice app inside. Both are made
/// only with Luwes.
class ExampleApp extends StatefulWidget {
  const ExampleApp({
    super.key,
    this.settings = const Settings(),
    this.home = const CatalogScreen(),
  });

  final Settings settings;
  final Widget home;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  late Settings _settings = widget.settings;

  @override
  Widget build(BuildContext context) {
    return LAudit(
      enabled: _settings.audit,
      hand: _settings.hand,
      child: SettingsScope(
        settings: _settings,
        change: (settings) => setState(() => _settings = settings),
        child: LuwesApp(
          title: 'Luwes',
          debugShowCheckedModeBanner: false,
          theme: _settings.look.theme,
          hand: _settings.hand,
          density: _settings.walking ? LDensity.walking : LDensity.regular,
          home: widget.home,
        ),
      ),
    );
  }
}
