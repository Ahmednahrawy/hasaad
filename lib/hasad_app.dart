import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config/app_links.dart';
import 'models/farm_finance.dart';
import 'models/zakat_models.dart';
import 'screens/alerts_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/distribution_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/farm_management_screen.dart';
import 'screens/fiqh_guide_screen.dart';
import 'screens/receipt_screen.dart';
import 'screens/records_screen.dart';
import 'screens/settings_screen.dart';
import 'services/local_store.dart';
import 'widgets/hasad_widgets.dart';

class HasadApp extends StatelessWidget {
  const HasadApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'حصاد — حاسبة زكاة الزروع',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: hasadGreen,
        primary: hasadGreen,
        secondary: const Color(0xFF2E7D32),
        surface: hasadCanvas,
      ),
      scaffoldBackgroundColor: hasadCanvas,
      fontFamily: 'NotoSansArabic',
      appBarTheme: const AppBarTheme(
        backgroundColor: hasadCanvas,
        foregroundColor: hasadInk,
        centerTitle: false,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: hasadBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: hasadBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: hasadGreen, width: 1.5),
        ),
      ),
    ),
    builder: (context, child) =>
        Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const HasadHome(),
  );
}

class HasadHome extends StatefulWidget {
  const HasadHome({super.key});

  @override
  State<HasadHome> createState() => _HasadHomeState();
}

class _HasadHomeState extends State<HasadHome> {
  late final Future<_LoadedApp> _loadFuture;
  int _selectedTab = 0;
  bool _showSettings = false;

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<_LoadedApp> _load() async {
    final store = await LocalStore.open();
    final records = await store.readRecords();
    final previousSalePrices = await store.readHarvestSalePrices();
    if (previousSalePrices.isNotEmpty) {
      for (var index = 0; index < records.length; index++) {
        final record = records[index];
        final previousPrice = previousSalePrices[record.id];
        if (record.salePricePerKg == null && previousPrice != null) {
          final updatedRecord = record.withSalePricePerKg(previousPrice);
          records[index] = updatedRecord;
          await store.saveRecord(updatedRecord);
        }
      }
      await store.clearHarvestSalePrices();
    }
    return _LoadedApp(
      store: store,
      records: records,
      settings: await store.readSettings(),
      expenses: await store.readExpenses(),
    );
  }

  Future<void> _saveRecord(_LoadedApp data, HarvestRecord record) async {
    await data.store.saveRecord(record);
    final records = await data.store.readRecords();
    if (mounted) setState(() => data.records = records);
  }

  Future<void> _deleteRecord(_LoadedApp data, String id) async {
    await data.store.deleteRecord(id);
    final records = await data.store.readRecords();
    if (mounted) setState(() => data.records = records);
  }

  Future<void> _saveSettings(_LoadedApp data, FarmSettings settings) async {
    await data.store.saveSettings(settings);
    if (mounted) setState(() => data.settings = settings);
  }

  Future<void> _saveExpense(_LoadedApp data, FarmExpense expense) async {
    await data.store.saveExpense(expense);
    final expenses = await data.store.readExpenses();
    if (mounted) setState(() => data.expenses = expenses);
  }

  Future<void> _deleteExpense(_LoadedApp data, String id) async {
    await data.store.deleteExpense(id);
    final expenses = await data.store.readExpenses();
    if (mounted) setState(() => data.expenses = expenses);
  }

  void _openReceipt(HarvestRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ReceiptScreen(record: record)),
    );
  }

  void _openDistribution(HarvestRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DistributionScreen(
          record: record,
          onOpenReceipt: () => _openReceipt(record),
        ),
      ),
    );
  }

  void _openGuide() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FiqhGuideScreen()));
  }

  void _selectTabFromDrawer(int index) {
    Navigator.of(context).pop();
    setState(() {
      _showSettings = false;
      _selectedTab = index;
    });
  }

  void _openSettingsFromDrawer() {
    Navigator.of(context).pop();
    setState(() => _showSettings = true);
  }

  Future<void> _shareApp() async {
    final text = appUpdateUrl.isEmpty
        ? 'جرّب تطبيق حصاد لإدارة سجلات المحاصيل وحساب زكاة الزروع.'
        : 'جرّب تطبيق حصاد لإدارة سجلات المحاصيل وحساب زكاة الزروع.\n$appUpdateUrl';
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تعذرت مشاركة التطبيق: $error')));
    }
  }

  Future<void> _openExternalLink({
    required String url,
    required String missingLinkMessage,
  }) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(missingLinkMessage)));
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null || !{'http', 'https'}.contains(uri.scheme)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('الرابط غير صالح.')));
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح الرابط على هذا الجهاز.')),
        );
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر فتح الرابط: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_LoadedApp>(
    future: _loadFuture,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Material(
          color: hasadCanvas,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'تعذر تحميل بيانات التطبيق: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Material(
          color: hasadCanvas,
          child: Center(child: CircularProgressIndicator(color: hasadGreen)),
        );
      }

      final data = snapshot.data!;
      final tabs = [
        CalculatorScreen(
          settings: data.settings,
          onSaveRecord: (record) => _saveRecord(data, record),
          onOpenDistribution: _openDistribution,
          onOpenReceipt: _openReceipt,
          onOpenGuide: _openGuide,
        ),
        RecordsScreen(
          records: data.records,
          onDelete: (id) => _deleteRecord(data, id),
          onSaveRecord: (record) => _saveRecord(data, record),
          onOpenReceipt: _openReceipt,
        ),
        AlertsScreen(
          settings: data.settings,
          onSettingsChanged: (settings) => _saveSettings(data, settings),
        ),
        ExpensesScreen(
          expenses: data.expenses,
          onSaveExpense: (expense) => _saveExpense(data, expense),
          onDeleteExpense: (id) => _deleteExpense(data, id),
        ),
        FarmManagementScreen(records: data.records, expenses: data.expenses),
      ];

      return Scaffold(
        appBar: AppBar(
          leading: Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              tooltip: 'فتح القائمة',
              icon: const Icon(Icons.menu),
            ),
          ),
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'حصاد',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
              ),
              Text(
                'حاسبة زكاة الزروع والثمار',
                style: TextStyle(fontSize: 11, color: hasadMuted),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _openGuide,
              tooltip: 'دليل النصاب والأحكام',
              icon: const Icon(Icons.menu_book_outlined),
            ),
            IconButton(
              onPressed: () => setState(() {
                _showSettings = false;
                _selectedTab = 2;
              }),
              tooltip: 'تنبيهات المواسم',
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        drawer: Drawer(
          child: SafeArea(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: const BoxDecoration(color: hasadGreen),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      const Icon(Icons.grass, color: Colors.white, size: 36),
                      const SizedBox(height: 8),
                      const Text(
                        'حصاد',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (data.settings.farmName.isNotEmpty)
                        Text(
                          data.settings.farmName,
                          style: const TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                ),
                for (var index = 0; index < _navigationItems.length; index++)
                  ListTile(
                    leading: Icon(
                      index == _selectedTab
                          ? _navigationItems[index].selectedIcon
                          : _navigationItems[index].icon,
                    ),
                    title: Text(_navigationItems[index].label),
                    selected: index == _selectedTab,
                    onTap: () => _selectTabFromDrawer(index),
                  ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    _showSettings ? Icons.person : Icons.person_outline,
                  ),
                  title: const Text('إعدادات الحساب والمزرعة'),
                  selected: _showSettings,
                  onTap: _openSettingsFromDrawer,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: const Text('مشاركة التطبيق'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _shareApp();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.system_update_alt),
                  title: const Text('تحديث التطبيق'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _openExternalLink(
                      url: appUpdateUrl,
                      missingLinkMessage: 'رابط تحديث التطبيق غير مضاف بعد.',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_border),
                  title: Text('تبرع لـ $techCompanyName'),
                  onTap: () async {
                    Navigator.of(context).pop();
                    await _openExternalLink(
                      url: donationUrl,
                      missingLinkMessage: 'رابط التبرع غير مضاف بعد.',
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        body: _showSettings
            ? SettingsScreen(
                settings: data.settings,
                onSave: (settings) => _saveSettings(data, settings),
              )
            : IndexedStack(index: _selectedTab, children: tabs),
        bottomNavigationBar: _showSettings
            ? null
            : NavigationBar(
                selectedIndex: _selectedTab,
                onDestinationSelected: (index) => setState(() {
                  _showSettings = false;
                  _selectedTab = index;
                }),
                destinations: _navigationItems
                    .map(
                      (item) => NavigationDestination(
                        icon: Icon(item.icon),
                        selectedIcon: Icon(item.selectedIcon),
                        label: item.label,
                      ),
                    )
                    .toList(),
              ),
      );
    },
  );
}

class _LoadedApp {
  _LoadedApp({
    required this.store,
    required this.records,
    required this.settings,
    required this.expenses,
  });

  final LocalStore store;
  List<HarvestRecord> records;
  FarmSettings settings;
  List<FarmExpense> expenses;
}

const _navigationItems = [
  _NavigationItem(
    icon: Icons.calculate_outlined,
    selectedIcon: Icons.calculate,
    label: 'الحاسبة',
  ),
  _NavigationItem(
    icon: Icons.agriculture_outlined,
    selectedIcon: Icons.agriculture,
    label: 'محاصيلي',
  ),
  _NavigationItem(
    icon: Icons.notifications_none,
    selectedIcon: Icons.notifications_active_outlined,
    label: 'المواسم',
  ),
  _NavigationItem(
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    label: 'المصروفات',
  ),
  _NavigationItem(
    icon: Icons.bar_chart_outlined,
    selectedIcon: Icons.bar_chart,
    label: 'التقارير',
  ),
];

class _NavigationItem {
  const _NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
