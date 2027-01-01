import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'data.dart';
import 'invoices.dart';

class ClientsScreen extends StatelessWidget {
  const ClientsScreen({super.key, required this.bar});

  final LBar bar;

  @override
  Widget build(BuildContext context) {
    return LScreen(
      title: 'Clients',
      bar: bar,
      primary: LButton(
        label: 'New client',
        icon: LIcons.plus,
        onPressed: () => Navigator.of(context)
            .push(LPageRoute<void>(builder: (_) => const NewClientScreen())),
      ),
      body: ListView(
        padding: const EdgeInsets.all(LSpace.s4),
        children: [
          LGroup(
            children: [
              for (final name in book.clients)
                LRow(
                  leading: LAvatar(name),
                  title: name,
                  chevron: true,
                  onPressed: () => Navigator.of(
                    context,
                  ).push(LPageRoute<void>(builder: (_) => ClientScreen(name))),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One client and every invoice they got.
class ClientScreen extends StatelessWidget {
  const ClientScreen(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: book,
    builder: (context, _) => LScreen(
      title: name,
      primary: LButton(
        label: 'New invoice',
        icon: LIcons.plus,
        onPressed: () => Navigator.of(context).push(
          LPageRoute<void>(builder: (_) => NewInvoiceScreen(client: name)),
        ),
      ),
      body: book.of(name).isEmpty
          ? const LEmpty(
              icon: LIcons.receipt,
              title: 'No invoices yet',
              message: 'Invoices you send to this client will be listed here.',
            )
          : ListView(
              padding: const EdgeInsets.all(LSpace.s4),
              children: [InvoiceGroup(book.of(name), named: false)],
            ),
    ),
  );
}

class NewClientScreen extends StatefulWidget {
  const NewClientScreen({super.key});

  @override
  State<NewClientScreen> createState() => _NewClientScreenState();
}

class _NewClientScreenState extends State<NewClientScreen> {
  final TextEditingController _name = TextEditingController();
  int _days = 14;
  bool _reminders = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    book.addClient(_name.text.trim());
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return LForm(
      onSubmit: _save,
      builder: (context, submit) => LScreen(
        title: 'New client',
        primary: LButton(
          label: 'Save client',
          busyLabel: 'Saving',
          onPressed: submit,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            LSpace.s4,
            LSpace.s2,
            LSpace.s4,
            LSpace.s4,
          ),
          child: Column(
            spacing: LSpace.s5,
            children: [
              LField(
                label: 'Client name',
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validate: (value) =>
                    value.trim().isEmpty ? 'Enter the client name' : null,
              ),
              LField(
                label: 'Phone number',
                hint: 'At least 10 digits',
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                validate: (value) {
                  final left = 10 - value.replaceAll(RegExp(r'\D'), '').length;
                  if (left <= 0) return null;
                  return '$left more digit${left == 1 ? '' : 's'} needed';
                },
              ),
              LGroup(
                children: [
                  LStepper(
                    label: 'Time to pay',
                    value: _days,
                    min: 7,
                    max: 90,
                    step: 7,
                    format: (value) => '$value days',
                    onChanged: (value) => setState(() => _days = value),
                  ),
                  LSwitch(
                    label: 'Reminders',
                    hint: 'Three days before the due date',
                    value: _reminders,
                    onChanged: (value) => setState(() => _reminders = value),
                  ),
                ],
              ),
              LField(label: 'Note', hint: 'Only you can see this', lines: 3),
            ],
          ),
        ),
      ),
    );
  }
}
