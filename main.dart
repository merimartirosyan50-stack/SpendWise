import 'package:flutter/material.dart';

const navy = Color(0xff1e2a5a);
const green = Color(0xffafdabc);

enum Category {
  food('Food', Icons.fastfood, Color(0xffd9b3b4)),
  transport('Transport', Icons.directions_transit, Color(0xff9aa3e9)),
  bills('Bills', Icons.home, Color(0xffe9dc70)),
  education('Education', Icons.school, Color(0xffd485d4)),
  other('Other', Icons.shopping_cart, green);

  const Category(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

class Entry {
  const Entry(this.name, this.cents, this.date, [this.category]);

  final String name;
  final int cents;
  final DateTime date;
  final Category? category;

  bool get isIncome => category == null;
}

String money(int cents) {
  final dollars = (cents.abs() ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final remainder = cents.abs() % 100;
  final decimals = remainder == 0
      ? ''
      : '.${remainder.toString().padLeft(2, '0')}';
  return '${cents < 0 ? '−' : ''}\$$dollars$decimals';
}

void main() => runApp(const SpendWise());

class SpendWise extends StatelessWidget {
  const SpendWise({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpendWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: navy),
        scaffoldBackgroundColor: navy,
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: const Welcome(),
    );
  }
}

class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white,
              foregroundColor: navy,
              child: Icon(Icons.account_balance_wallet, size: 32),
            ),
            const SizedBox(height: 22),
            const Text(
              'SpendWise',
              style: TextStyle(
                color: Colors.white,
                fontSize: 46,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
            ),
            const Text(
              'Take control of your money',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 32),
            FilledButton.tonal(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(builder: (_) => const Dashboard()),
              ),
              child: const Text('Get started'),
            ),
          ],
        ),
      ),
    );
  }
}

class Screen extends StatelessWidget {
  const Screen({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.radius = 20});
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: child,
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  static const openingBalance = 58000000;

  final entries = [
    Entry('Salary', 30000000, DateTime(2026, 9, 28)),
    Entry('Groceries', 4800000, DateTime(2026, 9, 26), Category.food),
    Entry('Transit pass', 3600000, DateTime(2026, 9, 24), Category.transport),
    Entry('Electricity', 2400000, DateTime(2026, 9, 20), Category.bills),
    Entry('Shopping', 1200000, DateTime(2026, 9, 18), Category.other),
    Entry('Freelance', 5000000, DateTime(2026, 8, 26)),
    Entry('Course', 21000000, DateTime(2026, 8, 10), Category.education),
  ];

  Future<void> addEntry({required bool income, Category? category}) async {
    final entry = await showDialog<Entry>(
      context: context,
      builder: (_) => EntryDialog(income: income, category: category),
    );
    if (!mounted || entry == null) return;
    setState(() => entries.insert(0, entry));
  }

  @override
  Widget build(BuildContext context) {
    final income = total(entries, income: true);
    final expenses = total(entries, income: false);
    return Screen(
      title: 'SpendWise',
      children: [
        Panel(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.key, color: navy),
            title: const Text('SSH բանալի'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SshInstructions()),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          radius: 34,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Balance'),
              const SizedBox(height: 8),
              Text(
                money(openingBalance + income - expenses),
                style: const TextStyle(
                  color: navy,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Divider(color: navy, thickness: 2, height: 28),
              Totals(income: income, expenses: expenses),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => addEntry(income: true),
                icon: const Icon(Icons.add, color: Color(0xff157011)),
                label: const Text('Add income'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: () => addEntry(income: false),
                icon: const Icon(Icons.remove, color: Color(0xff9c2430)),
                label: const Text('Add expense'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Expense categories',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Categories(
                    entries: entries,
                    addExpense: (category) =>
                        addEntry(income: false, category: category),
                  ),
                ),
              ),
              icon: const Icon(Icons.arrow_forward),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Panel(
          child: Column(
            children: [
              for (final entry in entries.take(5))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: entry.category?.color ?? green,
                    foregroundColor: navy,
                    child: Icon(entry.category?.icon ?? Icons.payments),
                  ),
                  title: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    MaterialLocalizations.of(context)
                        .formatShortDate(entry.date),
                  ),
                  trailing: Text(
                    '${entry.isIncome ? '+' : '−'}${money(entry.cents)}',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

int total(Iterable<Entry> entries, {required bool income}) => entries
    .where((entry) => entry.isIncome == income)
    .fold(0, (sum, entry) => sum + entry.cents);

class Totals extends StatelessWidget {
  const Totals({super.key, required this.income, required this.expenses});
  final int income;
  final int expenses;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: column(
            'Income',
            income,
            Icons.arrow_upward,
            const Color(0xff157011),
          ),
        ),
        Expanded(
          child: column(
            'Expenses',
            expenses,
            Icons.arrow_downward,
            const Color(0xff9c2430),
          ),
        ),
      ],
    );
  }

  Widget column(String label, int cents, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        Text(label),
        Text(money(cents), style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class Categories extends StatelessWidget {
  const Categories({
    super.key,
    required this.entries,
    required this.addExpense,
  });
  final List<Entry> entries;
  final Future<void> Function(Category) addExpense;

  @override
  Widget build(BuildContext context) {
    return Screen(
      title: 'Expense categories',
      children: [
        for (final category in Category.values.take(4))
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Card(
              color: Colors.white,
              shape: const RoundedRectangleBorder(),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leading: CircleAvatar(
                  backgroundColor: category.color,
                  foregroundColor: Colors.black,
                  child: Icon(category.icon),
                ),
                title: Text(
                  category.label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () => addExpense(category),
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: IconButton.filledTonal(
            tooltip: 'Monthly Summary',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Summary(entries: entries),
              ),
            ),
            icon: const Icon(Icons.arrow_forward),
          ),
        ),
      ],
    );
  }
}

class Summary extends StatefulWidget {
  const Summary({super.key, required this.entries});
  final List<Entry> entries;

  @override
  State<Summary> createState() => _SummaryState();
}

class _SummaryState extends State<Summary> {
  DateTime month = DateTime(2026, 9);

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final months = {
      DateTime(2026, 9),
      for (final entry in widget.entries)
        DateTime(entry.date.year, entry.date.month),
    }.toList()..sort((first, second) => second.compareTo(first));
    final monthly = widget.entries.where(
      (entry) =>
          entry.date.year == month.year && entry.date.month == month.month,
    );
    final income = total(monthly, income: true);
    final expenses = total(monthly, income: false);
    final breakdown = <Category, int>{};
    for (final entry in monthly) {
      final category = entry.category;
      if (category != null) {
        breakdown.update(
          category,
          (value) => value + entry.cents,
          ifAbsent: () => entry.cents,
        );
      }
    }
    return Screen(
      title: 'Monthly Summary',
      children: [
        Center(
          child: DropdownButton<DateTime>(
            value: month,
            dropdownColor: navy,
            iconEnabledColor: Colors.white,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            items: [
              for (final item in months)
                DropdownMenuItem(
                  value: item,
                  child: Text(localizations.formatMonthYear(item)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => month = value);
            },
          ),
        ),
        const SizedBox(height: 16),
        Panel(
          radius: 0,
          child: Column(
            children: [
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  child: Icon(Icons.account_balance_wallet),
                ),
                title: Text(
                  money(income - expenses),
                  style: const TextStyle(
                    color: navy,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: const Text('Net total'),
              ),
              const SizedBox(height: 16),
              Totals(income: income, expenses: expenses),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Panel(
          radius: 0,
          child: Column(
            children: [
              if (breakdown.isEmpty) const Text('No expenses this month.'),
              for (final category in Category.values)
                if (breakdown.containsKey(category))
                  ListTile(
                    leading: CircleAvatar(
                      radius: 10,
                      backgroundColor: category.color,
                    ),
                    title: Text(category.label),
                    trailing: Text(
                      '${(breakdown[category]! * 100 / expenses).toStringAsFixed(0)}%',
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class EntryDialog extends StatefulWidget {
  const EntryDialog({super.key, required this.income, this.category});
  final bool income;
  final Category? category;

  @override
  State<EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<EntryDialog> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final amount = TextEditingController();
  late Category category = widget.category ?? Category.food;

  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    super.dispose();
  }

  int? readCents(String value) {
    final parts = value.trim().replaceAll(',', '.').split('.');
    if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(parts.join('.')))
      return null;
    final cents =
        int.parse(parts.first) * 100 +
        (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
    return cents > 0 ? cents : null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.income ? 'Add income' : 'Add expense'),
      content: SingleChildScrollView(
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Enter a description' : null,
              ),
              TextFormField(
                controller: amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Amount (USD)'),
                validator: (value) => readCents(value ?? '') == null
                    ? 'Enter a positive amount with up to two decimals'
                    : null,
              ),
              if (!widget.income)
                DropdownButtonFormField<Category>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final item in Category.values)
                      DropdownMenuItem(value: item, child: Text(item.label)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => category = value);
                  },
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!form.currentState!.validate()) return;
            Navigator.pop(
              context,
              Entry(
                name.text.trim(),
                readCents(amount.text)!,
                DateTime.now(),
                widget.income ? null : category,
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class SshInstructions extends StatelessWidget {
  const SshInstructions({super.key});

  @override
  Widget build(BuildContext context) {
    return const Screen(
      title: 'SSH բանալի',
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Վերջնաժամկետը՝ դեկտեմբերի 11, 2026, ժամը 01:30 '
                '(Երևանի ժամանակով)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Դասախոսին տեքստով ուղարկիր անունդ, ազգանունդ և '
                'SSH հանրային բանալու ամբողջ տողը։',
              ),
              SizedBox(height: 8),
              Text(
                'Ոչ մի դեպքում չուղարկեք .pub-ով չավարտվող ֆայլերի պարունակությունը:',
                style: TextStyle(
                  color: Color(0xff9c2430),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Բանալու ստեղծում',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Եթե արդեն ունես SSH հանրային բանալի, օգտագործիր այն։ '
                'Նոր բանալի ստեղծելու համար Windows-ում բացիր PowerShell-ը, '
                'իսկ macOS-ում կամ Linux-ում՝ Terminal-ը։',
              ),
              SizedBox(height: 8),
              SelectableText(r'ssh-keygen -t ed25519 -C "Your Name"'),
              SizedBox(height: 8),
              Text(
                'Your Name-ի փոխարեն գրիր անունդ և ազգանունդ։ '
                'Սեղմիր Enter՝ պահպանման տեղը հաստատելու համար։ '
                'Կարող ես սահմանել և կրկնել գաղտնաբառը կամ երկու անգամ '
                'սեղմել Enter։ Եթե ծրագիրը հարցնի՝ վերագրե՞լ առկա բանալին, '
                'գրիր n։',
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Հանրային բանալու պատճենում',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text('Windows · PowerShell'),
              SelectableText(
                r'Get-Content "$env:USERPROFILE\.ssh\id_ed25519.pub" | Set-Clipboard',
              ),
              SizedBox(height: 12),
              Text('macOS · Terminal'),
              SelectableText('pbcopy < ~/.ssh/id_ed25519.pub'),
              SizedBox(height: 12),
              Text('Linux · Terminal'),
              SelectableText('cat ~/.ssh/id_ed25519.pub'),
              SizedBox(height: 8),
              Text(
                'Linux-ում նշիր և պատճենիր ցուցադրված ամբողջ տողը։ '
                'Եթե բանալուդ .pub ֆայլն այլ անուն ունի, օգտագործիր այդ անունը։',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
