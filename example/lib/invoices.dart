import 'package:flutter/widgets.dart';
import 'package:luwes/luwes.dart';

import 'clients.dart';
import 'data.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    Widget group(String title, List<Invoice> invoices) => LGroup(
      title: title,
      children: [
        for (final invoice in invoices)
          LRow(
            title: invoice.client,
            subtitle: invoice.note,
            value: money(invoice.amount),
            onPressed: () => Navigator.of(context)
                .push(LPageRoute<void>(builder: (_) => InvoiceScreen(invoice))),
          ),
      ],
    );
    return LScreen(
      title: 'Invoices',
      status: 'Saved 9:41',
      bar: widget.bar,
      tools: [LTool.filter(onPressed: _filter)],
      primary: LFan(
        label: 'New',
        items: [
          LFanItem('Invoice', LIcons.receipt, onPressed: () {}),
          LFanItem('Proposal', LIcons.tag, onPressed: () {}),
          LFanItem(
            'Client',
            LIcons.person,
            onPressed: () => Navigator.of(
              context,
            ).push(LPageRoute<void>(builder: (_) => const NewClientScreen())),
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
                if (book.unpaid.isNotEmpty) group('Unpaid', book.unpaid),
                if (_showPaid && book.paid.isNotEmpty) ...[
                  const SizedBox(height: LSpace.s5),
                  group('Recently paid', book.paid),
                ],
              ],
            ),
    );
  }
}

class InvoiceScreen extends StatelessWidget {
  const InvoiceScreen(this.invoice, {super.key});

  final Invoice invoice;

  void _more(BuildContext context) {
    final navigator = Navigator.of(context);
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
            navigator.pop();
          },
        ),
        if (!invoice.paid)
          LAction(
            label: 'Mark as paid',
            icon: LIcons.check,
            onPressed: () {
              book.markPaid(invoice);
              navigator.pop();
            },
          ),
        LAction(label: 'Copy link', icon: LIcons.copy, onPressed: () {}),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Luwes.of(context);
    return LScreen(
      title: invoice.client,
      header: Text(
        money(invoice.amount),
        style: theme.type.figure.copyWith(color: theme.colors.ink),
      ),
      tools: [
        LTool(
          label: 'More',
          icon: LIcons.more,
          onPressed: () => _more(context),
        ),
      ],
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
          const SizedBox(height: LSpace.s5),
          LNotice(
            title: 'Payment is final',
            message: 'Money sent to a bank account cannot be called back.',
            tone: LTone.neutral,
            action: LButton.quiet(
              label: 'Pay now',
              onPressed: () => showLConfirm(
                context,
                title: 'Pay ${money(invoice.amount)} to ${invoice.client}?',
                consequence:
                    'The money leaves your account at once and cannot be '
                    'called back.',
                confirmLabel: 'Pay ${money(invoice.amount)}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
