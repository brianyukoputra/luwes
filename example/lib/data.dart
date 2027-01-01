import 'package:flutter/widgets.dart';

/// Made-up invoices.
@immutable
class Invoice {
  const Invoice(this.client, this.amount, this.note, {this.paid = false});

  final String client;
  final int amount;
  final String note;
  final bool paid;

  Invoice markPaid() => Invoice(client, amount, 'Paid today', paid: true);
}

/// Writes 6500 as $6,500.
String money(int amount) {
  final digits = '$amount';
  final out = StringBuffer(r'$');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return '$out';
}

/// The list every screen reads and changes.
class Book extends ChangeNotifier {
  final List<Invoice> _all = [
    const Invoice('Lantern Studio', 6500, 'Due tomorrow'),
    const Invoice('Jasmine Clinic', 4250, 'Due January 12'),
    const Invoice('Daylight Store', 3900, 'Seen 2 days ago'),
    const Invoice('Harbor Library', 2300, 'Sent yesterday'),
    const Invoice('Copper Garage', 1500, 'Sent 3 days ago'),
    const Invoice('Dusk Cafe', 2750, 'Paid January 3', paid: true),
    const Invoice('Lantern Studio', 5000, 'Paid December 28', paid: true),
  ];

  final List<String> clients = [
    'Copper Garage',
    'Daylight Store',
    'Dusk Cafe',
    'Harbor Library',
    'Jasmine Clinic',
    'Lantern Studio',
  ];

  List<Invoice> get unpaid => [
    for (final i in _all)
      if (!i.paid) i,
  ];

  List<Invoice> get paid => [
    for (final i in _all)
      if (i.paid) i,
  ];

  List<Invoice> of(String client) => [
    for (final i in _all)
      if (i.client == client) i,
  ];

  int get total => unpaid.fold(0, (sum, i) => sum + i.amount);

  /// Removes an invoice and returns what puts it back.
  VoidCallback remove(Invoice invoice) {
    final at = _all.indexOf(invoice);
    _all.removeAt(at);
    notifyListeners();
    return () {
      _all.insert(at.clamp(0, _all.length), invoice);
      notifyListeners();
    };
  }

  void markPaid(Invoice invoice) {
    _all[_all.indexOf(invoice)] = invoice.markPaid();
    notifyListeners();
  }

  void add(Invoice invoice) {
    _all.insert(0, invoice);
    if (!clients.contains(invoice.client)) addClient(invoice.client);
    notifyListeners();
  }

  void addClient(String name) {
    clients
      ..add(name)
      ..sort();
    notifyListeners();
  }
}

Book book = Book();
