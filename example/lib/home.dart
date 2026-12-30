import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'clients.dart';
import 'data.dart';
import 'invoices.dart';
import 'parts.dart';
import 'settings.dart';

/// Switches between the four main screens.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: book,
      builder: (context, _) {
        final bar = LBar(
          items: [
            LBarItem('Invoices', LIcons.receipt, count: book.unpaid.length),
            const LBarItem('Clients', LIcons.person),
            const LBarItem('Parts', LIcons.star),
            const LBarItem('Settings', LIcons.settings),
          ],
          current: _current,
          onSelect: (index) => setState(() => _current = index),
        );
        return switch (_current) {
          0 => InvoicesScreen(bar: bar),
          1 => ClientsScreen(bar: bar),
          2 => PartsScreen(bar: bar),
          _ => SettingsScreen(bar: bar),
        };
      },
    );
  }
}
