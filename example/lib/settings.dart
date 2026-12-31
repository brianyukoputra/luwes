import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

/// The themes to choose from. Three of them are made from four brand colors.
enum Look {
  system('Same as the phone'),
  sea('Sea'),
  garden('Garden'),
  nightMarket('Night market');

  const Look(this.label);

  final String label;

  LTheme? get theme => switch (this) {
    system => null,
    sea => LTheme(
      surface: const Color(0xFFEEF5F7),
      ink: const Color(0xFF0C2A36),
      action: const Color(0xFF0B5A78),
      active: const Color(0xFFFF9C78),
    ),
    garden => LTheme(
      surface: const Color(0xFFF6F3F7),
      ink: const Color(0xFF2A1631),
      action: const Color(0xFF6A1F5C),
      active: const Color(0xFFBFE04A),
    ),
    nightMarket => LTheme(
      surface: const Color(0xFF15122A),
      ink: const Color(0xFFF3EFFF),
      action: const Color(0xFFFFB3D6),
      active: const Color(0xFF43E0C0),
    ),
  };
}

@immutable
class Settings {
  const Settings({
    this.hand = LHand.right,
    this.walking = false,
    this.audit = false,
    this.look = Look.system,
  });

  final LHand hand;
  final bool walking;
  final bool audit;
  final Look look;

  Settings copyWith({LHand? hand, bool? walking, bool? audit, Look? look}) =>
      Settings(
        hand: hand ?? this.hand,
        walking: walking ?? this.walking,
        audit: audit ?? this.audit,
        look: look ?? this.look,
      );
}

/// Makes the settings available to every screen.
class SettingsScope extends InheritedWidget {
  const SettingsScope({
    super.key,
    required this.settings,
    required this.change,
    required super.child,
  });

  final Settings settings;
  final ValueChanged<Settings> change;

  static SettingsScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SettingsScope>()!;

  @override
  bool updateShouldNotify(SettingsScope old) => settings != old.settings;
}

/// The settings as a screen of the invoice app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.bar});

  final LBar bar;

  @override
  Widget build(BuildContext context) => LScreen(
    title: 'Settings',
    bar: bar,
    body: ListView(
      padding: const EdgeInsets.all(LSpace.s4),
      children: const [SettingsControls()],
    ),
  );
}

/// Opens the settings over any screen.
Future<void> showLook(BuildContext context) => showLSheet<void>(
  context,
  title: 'Look',
  builder: (_) => const SettingsControls(),
);

class SettingsControls extends StatelessWidget {
  const SettingsControls({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = SettingsScope.of(context);
    final settings = scope.settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: LSpace.s5,
      children: [
        LSegments<LHand>(
          label: 'Holding hand',
          options: const [
            LOption(LHand.left, 'Left'),
            LOption(LHand.right, 'Right'),
          ],
          value: settings.hand,
          onChanged: (hand) => scope.change(settings.copyWith(hand: hand)),
        ),
        LGroup(
          children: [
            LSwitch(
              label: 'Walking mode',
              hint: 'Buttons grow from 9.2 to 14 mm',
              value: settings.walking,
              onChanged: (on) => scope.change(settings.copyWith(walking: on)),
            ),
            LSwitch(
              label: 'Show thumb reach',
              hint: 'Draws LAudit over the app, in debug mode',
              value: settings.audit,
              onChanged: (on) => scope.change(settings.copyWith(audit: on)),
            ),
          ],
        ),
        LChoice<Look>(
          title: 'Colors',
          options: [for (final look in Look.values) LOption(look, look.label)],
          value: settings.look,
          onChanged: (look) => scope.change(settings.copyWith(look: look)),
        ),
      ],
    );
  }
}
