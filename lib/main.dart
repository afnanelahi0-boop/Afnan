import 'package:flutter/material.dart';

void main() => runApp(const AfnanApp());

class AfnanApp extends StatefulWidget {
  const AfnanApp({super.key});
  @override
  State<AfnanApp> createState() => _AfnanAppState();
}

class _AfnanAppState extends State<AfnanApp> {
  ThemeMode mode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Afnan Software',
    debugShowCheckedModeBanner: false,
    themeMode: mode,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF0878F9), useMaterial3: true),
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xFF0878F9),
      scaffoldBackgroundColor: const Color(0xFF07172F),
      useMaterial3: true,
    ),
    home: HomePage(
      dark: mode == ThemeMode.dark,
      toggle: () => setState(() => mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark),
    ),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.dark, required this.toggle});
  final bool dark;
  final VoidCallback toggle;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;
  final names = const ['Dashboard', 'Sales', 'Purchases', 'Inventory', 'Accounting', 'Salesmen', 'Settings'];
  final icons = const [Icons.dashboard, Icons.receipt_long, Icons.shopping_cart, Icons.inventory_2, Icons.account_balance, Icons.people, Icons.settings];

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final content = selected == 0
      ? const Dashboard()
      : selected == 1
        ? const InvoiceWorkspace()
        : PlaceholderPage(title: names[selected]);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AFNAN SOFTWARE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: [
          if (wide) const Center(child: Text('Ghufran Enterprises Okara')),
          IconButton(onPressed: widget.toggle, icon: Icon(widget.dark ? Icons.light_mode : Icons.dark_mode)),
        ],
      ),
      body: Row(children: [
        if (wide) NavigationRail(
          selectedIndex: selected,
          onDestinationSelected: (v) => setState(() => selected = v),
          labelType: NavigationRailLabelType.all,
          destinations: List.generate(names.length, (i) => NavigationRailDestination(icon: Icon(icons[i]), label: Text(names[i]))),
        ),
        Expanded(child: content),
      ]),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (v) => setState(() => selected = v),
        destinations: List.generate(names.length, (i) => NavigationDestination(icon: Icon(icons[i]), label: names[i])),
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context) {
    final metrics = [('Total Sales', 'Demo'), ('Purchases', 'Demo'), ('Gross Profit', 'Demo'), ('Cash in Hand', 'Demo')];
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('Business Overview', style: Theme.of(context).textTheme.headlineMedium),
      const Text('Ghufran Enterprises Okara · Illustrative dashboard'),
      const SizedBox(height: 20),
      GridView.count(
        crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: metrics.map((m) => Card(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(m.$1, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(m.$2, style: Theme.of(context).textTheme.titleLarge),
          ]),
        ))).toList(),
      ),
      const SizedBox(height: 16),
      const Card(child: Padding(
        padding: EdgeInsets.all(16),
        child: Text('Demo interface only. Production accounting and inventory functions are not connected yet.'),
      )),
    ]);
  }
}

class InvoiceWorkspace extends StatelessWidget {
  const InvoiceWorkspace({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    Text('New Sales Invoice', style: Theme.of(context).textTheme.headlineMedium),
    const SizedBox(height: 16),
    const TextField(decoration: InputDecoration(labelText: 'Customer', border: OutlineInputBorder())),
    const SizedBox(height: 12),
    const TextField(decoration: InputDecoration(labelText: 'Search medicine / barcode / batch', border: OutlineInputBorder())),
    const SizedBox(height: 12),
    const Card(child: ListTile(title: Text('Invoice workspace'), subtitle: Text('Product rows, batch/expiry, quantity, rate, discount and totals are planned for the next phase.'))),
    const Card(child: ListTile(title: Text('Hold & Resume'), subtitle: Text('Draft workflow placeholder.'))),
  ]);
}

class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Center(child: Text('$title module — implementation pending', style: Theme.of(context).textTheme.titleLarge));
}
