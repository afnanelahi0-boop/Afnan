import 'package:flutter/material.dart';

void main() => runApp(const AfnanApp());

class AfnanApp extends StatefulWidget {
  const AfnanApp({super.key});

  @override
  State<AfnanApp> createState() => _AfnanAppState();
}

class _AfnanAppState extends State<AfnanApp> {
  ThemeMode mode = ThemeMode.dark;

  void toggleTheme() => setState(() {
    mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF07172F);
    const blue = Color(0xFF0878F9);
    const gold = Color(0xFFE8B43A);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Afnan Software',
      themeMode: mode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        scaffoldBackgroundColor: const Color(0xFFF3F6FB),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
          surface: const Color(0xFF102544),
        ),
        scaffoldBackgroundColor: navy,
        useMaterial3: true,
      ),
      home: ErpShell(
        isDark: mode == ThemeMode.dark,
        onThemeToggle: toggleTheme,
      ),
    );
  }
}

class ErpShell extends StatefulWidget {
  const ErpShell({
    super.key,
    required this.isDark,
    required this.onThemeToggle,
  });

  final bool isDark;
  final VoidCallback onThemeToggle;

  @override
  State<ErpShell> createState() => _ErpShellState();
}

class _ErpShellState extends State<ErpShell> {
  int selected = 0;
  final pages = const [
    DashboardPage(),
    InvoicePage(),
    SimplePage(title: 'Purchases', subtitle: 'Purchase management module'),
    SimplePage(title: 'Inventory', subtitle: 'Products, batches and expiry'),
    SimplePage(title: 'Accounting', subtitle: 'Ledgers and financial reports'),
    SimplePage(title: 'Salesmen', subtitle: 'Order booking and recovery'),
    SimplePage(title: 'Settings', subtitle: 'Company, users and permissions'),
  ];

  final labels = const [
    'Dashboard', 'Sales', 'Purchases', 'Inventory',
    'Accounting', 'Salesmen', 'Settings'
  ];
  final icons = const [
    Icons.dashboard_rounded, Icons.receipt_long_rounded,
    Icons.shopping_cart_rounded, Icons.inventory_2_rounded,
    Icons.account_balance_rounded, Icons.people_alt_rounded,
    Icons.settings_rounded
  ];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final gold = const Color(0xFFE8B43A);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF168BFF), Color(0xFFE8B43A)],
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(Icons.change_history_rounded,
                color: Colors.white, size: 27),
          ),
          const SizedBox(width: 10),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AFNAN SOFTWARE',
                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text('Smart Business. Better Tomorrow.',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w400)),
          ]),
        ]),
        actions: [
          if (wide)
            const Center(child: Text('Ghufran Enterprises Okara',
                style: TextStyle(fontWeight: FontWeight.w600))),
          IconButton(
            tooltip: widget.isDark ? 'Switch to Light' : 'Switch to Dark',
            onPressed: widget.onThemeToggle,
            icon: Icon(widget.isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(children: [
        if (wide)
          NavigationRail(
            selectedIndex: selected,
            onDestinationSelected: (v) => setState(() => selected = v),
            labelType: NavigationRailLabelType.all,
            destinations: List.generate(labels.length, (i) =>
              NavigationRailDestination(icon: Icon(icons[i]),
                  label: Text(labels[i]))),
          ),
        Expanded(child: pages[selected]),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (v) => setState(() => selected = v),
        destinations: List.generate(labels.length, (i) =>
          NavigationDestination(icon: Icon(icons[i]), label: labels[i])),
      ),
      floatingActionButton: selected == 1
          ? FloatingActionButton.extended(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text(
                  'Demo only: invoice posting is not connected yet.')),
              ),
              icon: const Icon(Icons.save),
              label: const Text('Save draft'),
            )
          : null,
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('Total Sales', 'Rs. 4.25M', Icons.trending_up, const Color(0xFF0878F9)),
      ('Purchases', 'Rs. 3.12M', Icons.shopping_bag, const Color(0xFF159B70)),
      ('Gross Profit', 'Rs. 1.13M', Icons.bar_chart, const Color(0xFF7955D9)),
      ('Cash in Hand', 'Demo', Icons.payments, const Color(0xFFB97818)),
    ];
    return ListView(padding: const EdgeInsets.all(18), children: [
      Text('Business Overview',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text('Ghufran Enterprises Okara · Demo dashboard',
          style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 18),
      LayoutBuilder(builder: (context, c) {
        final count = c.maxWidth > 1000 ? 4 : c.maxWidth > 550 ? 2 : 1;
        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: count == 1 ? 3.2 : 1.8,
          crossAxisSpacing: 12, mainAxisSpacing: 12,
          children: cards.map((item) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Icon(item.$3, color: item.$4, size: 27),
                Text(item.$1),
                Text(item.$2, style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
              ]),
            ),
          )).toList(),
        );
      }),
      const SizedBox(height: 18),
      Card(child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Quick Actions',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, children: const [
            ActionChip(avatar: Icon(Icons.add_shopping_cart),
                label: Text('New Invoice')),
            ActionChip(avatar: Icon(Icons.add_box), label: Text('Add Product')),
            ActionChip(avatar: Icon(Icons.person_add), label: Text('Add Customer')),
            ActionChip(avatar: Icon(Icons.assignment), label: Text('Salesman Booking')),
          ]),
        ]),
      )),
      const SizedBox(height: 18),
      const Card(child: Padding(
        padding: EdgeInsets.all(18),
        child: Text('Production modules are not connected yet. All displayed figures are illustrative demo values.'),
      )),
    ]);
  }
}

class InvoicePage extends StatelessWidget {
  const InvoicePage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text('New Sales Invoice (F8)',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 14),
      const TextField(decoration: InputDecoration(
        labelText: 'Customer', border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person_search))),
      const SizedBox(height: 12),
      const TextField(decoration: InputDecoration(
        labelText: 'Search medicine / barcode / batch',
        border: OutlineInputBorder(), prefixIcon: Icon(Icons.qr_code_scanner))),
      const SizedBox(height: 12),
      const Card(child: ListTile(
        title: Text('Invoice workspace'),
        subtitle: Text('Product rows, batch/expiry, quantity, rate, discount and totals will be implemented in the next development phase.'),
      )),
      const Card(child: ListTile(
        leading: Icon(Icons.pause_circle_outline),
        title: Text('Hold & Resume'),
        subtitle: Text('Draft invoice workflow — not connected yet.'),
      )),
    ],
  );
}

class SimplePage extends StatelessWidget {
  const SimplePage({super.key, required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.construction, size: 48),
        const SizedBox(height: 12),
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 6),
        Text(subtitle),
        const SizedBox(height: 12),
        const Text('Module planned — implementation pending.'),
      ]),
    ),
  );
}
