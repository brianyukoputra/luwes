import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'clients.dart';
import 'copy.dart';
import 'data.dart';

/// Invoices on one card. Each one opens when it is pressed.
class InvoiceGroup extends StatelessWidget {
  const InvoiceGroup(this.invoices, {super.key, this.title, this.named = true});

  final List<Invoice> invoices;
  final String? title;

  /// Whether each row says who the client is.
  final bool named;

  @override
  Widget build(BuildContext context) => LGroup(
    title: title,
    children: [
      for (final invoice in invoices)
        LRow(
          title: named ? invoice.client : invoice.note,
          subtitle: named ? invoice.note : null,
          value: money(invoice.amount),
          onPressed: () => Navigator.of(context)
              .push(LPageRoute<void>(builder: (_) => InvoiceScreen(invoice))),
        ),
    ],
  );
}

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key, required this.bar});

  final LBar bar;

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  bool _showPaid = true;

  void _filter() => showLSheet<void>(
    context,
    title: 'Show',
    builder: (context) => StatefulBuilder(
      builder: (context, rebuild) => LGroup(
        children: [
          LSwitch(
            label: 'Paid invoices',
            value: _showPaid,
            onChanged: (on) {
              setState(() => _showPaid = on);
              rebuild(() {});
            },
          ),
        ],
      ),
    ),
  );

  void _open(Widget screen) =>
      Navigator.of(context).push(LPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return LScreen(
      title: 'Invoices',
      status: 'Saved 9:41',
      bar: widget.bar,
      tools: [LTool.filter(onPressed: _filter)],
      primary: LFan(
        label: 'New',
        items: [
          LFanItem(
            'Invoice',
            LIcons.receipt,
            onPressed: () => _open(const NewInvoiceScreen()),
          ),
          LFanItem(
            'Client',
            LIcons.person,
            onPressed: () => _open(const NewClientScreen()),
          ),
        ],
      ),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            money(book.total),
            style: theme.type.figure.copyWith(color: theme.colors.ink),
          ),
          Text(
            'unpaid across ${book.unpaid.length} invoices',
            style: theme.type.body.copyWith(color: theme.colors.inkMuted),
          ),
        ],
      ),
      body: book.unpaid.isEmpty && book.paid.isEmpty
          ? const LEmpty(
              icon: LIcons.receipt,
              title: 'No invoices yet',
              message: 'Invoices you send will be listed here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                LSpace.s4,
                0,
                LSpace.s4,
                LSpace.s4,
              ),
              children: [
                if (book.unpaid.isNotEmpty)
                  InvoiceGroup(book.unpaid, title: 'Unpaid'),
                if (_showPaid && book.paid.isNotEmpty) ...[
                  const SizedBox(height: LSpace.s5),
                  InvoiceGroup(book.paid, title: 'Recently paid'),
                ],
              ],
            ),
    );
  }
}

class InvoiceScreen extends StatefulWidget {
  const InvoiceScreen(this.invoice, {super.key});

  final Invoice invoice;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  /// What happened after copying the link.
  String? _copied;

  Future<void> _copyLink() async {
    final done = await copy('https://example.com/invoices/42');
    if (!mounted) return;
    setState(
      () => _copied = done
          ? 'The link is copied.'
          : 'This browser did not let the page copy the link.',
    );
  }

  void _markPaid() {
    book.markPaid(widget.invoice);
    Navigator.of(context).pop();
  }

  Future<void> _pay() async {
    final invoice = widget.invoice;
    final sure = await showLConfirm(
      context,
      title: 'Pay ${money(invoice.amount)} to ${invoice.client}?',
      consequence:
          'The money leaves your account at once and cannot be called back.',
      confirmLabel: 'Pay ${money(invoice.amount)}',
    );
    if (sure && mounted) _markPaid();
  }

  void _more() {
    final invoice = widget.invoice;
    showLActions(
      context,
      title: '${invoice.client}, ${money(invoice.amount)}',
      actions: [
        LAction(
          label: 'Delete invoice',
          icon: LIcons.trash,
          danger: true,
          onPressed: () {
            // Delete first, then offer to take it back on the screen below.
            final restore = book.remove(invoice);
            LUndo.show(
              context,
              message: '${invoice.client} invoice deleted',
              onUndo: restore,
            );
            Navigator.of(context).pop();
          },
        ),
        if (!invoice.paid)
          LAction(
            label: 'Mark as paid',
            icon: LIcons.check,
            onPressed: _markPaid,
          ),
        LAction(label: 'Copy link', icon: LIcons.copy, onPressed: _copyLink),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoice;
    final theme = Luwes.of(context);
    return LScreen(
      title: invoice.client,
      header: Text(
        money(invoice.amount),
        style: theme.type.figure.copyWith(color: theme.colors.ink),
      ),
      tools: [LTool(label: 'More', icon: LIcons.more, onPressed: _more)],
      primary: LButton(
        label: 'Remind',
        icon: LIcons.bell,
        busyLabel: 'Sending',
        doneLabel: 'Sent',
        onPressed: invoice.paid
            ? null
            : () => Future<void>.delayed(const Duration(milliseconds: 2500)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(LSpace.s4, 0, LSpace.s4, LSpace.s4),
        children: [
          if (_copied case final copied?) ...[
            LNotice(message: copied),
            const SizedBox(height: LSpace.s4),
          ],
          Align(
            alignment: Alignment.centerLeft,
            child: LBadge(
              invoice.note,
              tone: invoice.paid ? LTone.success : LTone.warning,
            ),
          ),
          const SizedBox(height: LSpace.s5),
          LGroup(
            title: 'Work',
            children: [
              LRow(
                title: 'Design',
                subtitle: '32 hours',
                value: money(invoice.amount * 3 ~/ 5),
              ),
              LRow(
                title: 'Photos',
                subtitle: '1 day',
                value: money(invoice.amount * 2 ~/ 5),
              ),
            ],
          ),
          if (!invoice.paid) ...[
            const SizedBox(height: LSpace.s5),
            LNotice(
              title: 'Payment is final',
              message: 'Money sent to a bank account cannot be called back.',
              action: LButton.quiet(
                label: 'Pay now',
                onPressed: () {
                  _pay();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class NewInvoiceScreen extends StatefulWidget {
  const NewInvoiceScreen({super.key, this.client = ''});

  /// Filled in already when it opens from a client.
  final String client;

  @override
  State<NewInvoiceScreen> createState() => _NewInvoiceScreenState();
}

class _NewInvoiceScreenState extends State<NewInvoiceScreen> {
  late final TextEditingController _client = TextEditingController(
    text: widget.client,
  );
  final TextEditingController _amount = TextEditingController();
  int _days = 14;

  @override
  void dispose() {
    _client.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    book.add(
      Invoice(
        _client.text.trim(),
        int.parse(_amount.text),
        'Due in $_days days',
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => LForm(
    onSubmit: _save,
    builder: (context, submit) => LScreen(
      title: 'New invoice',
      primary: LButton(
        label: 'Save invoice',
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
              controller: _client,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              validate: (value) =>
                  value.trim().isEmpty ? 'Enter the client name' : null,
            ),
            LField(
              label: 'Amount',
              controller: _amount,
              before: r'$',
              keyboardType: TextInputType.number,
              validate: (value) => (int.tryParse(value) ?? 0) > 0
                  ? null
                  : 'Enter a whole number, such as 1500',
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
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
