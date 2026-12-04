import 'package:material_ui/material_ui.dart';

import 'models/zakat_models.dart';
import 'screens/alerts_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/distribution_screen.dart';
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

  @override
  void initState() {
    super.initState();
    _loadFuture = _load();
  }

  Future<_LoadedApp> _load() async {
    final store = await LocalStore.open();
    return _LoadedApp(
      store: store,
      records: await store.readRecords(),
      settings: await store.readSettings(),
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

  void _openReceipt(HarvestRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReceiptScreen(record: record),
      ),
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
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FiqhGuideScreen()),
    );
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
          child: Center(
            child: CircularProgressIndicator(color: hasadGreen),
          ),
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
          onOpenReceipt: _openReceipt,
        ),
        AlertsScreen(
          settings: data.settings,
          onSettingsChanged: (settings) => _saveSettings(data, settings),
        ),
        SettingsScreen(
          settings: data.settings,
          onSave: (settings) => _saveSettings(data, settings),
        ),
      ];

      return Scaffold(
        appBar: AppBar(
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
              onPressed: () => setState(() => _selectedTab = 2),
              tooltip: 'تنبيهات المواسم',
              icon: const Icon(Icons.notifications_none),
            ),
          ],
        ),
        body: IndexedStack(index: _selectedTab, children: tabs),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (index) =>
              setState(() => _selectedTab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'الحاسبة',
            ),
            NavigationDestination(
              icon: Icon(Icons.agriculture_outlined),
              selectedIcon: Icon(Icons.agriculture),
              label: 'محاصيلي',
            ),
            NavigationDestination(
              icon: Icon(Icons.notifications_none),
              selectedIcon: Icon(Icons.notifications_active_outlined),
              label: 'المواسم',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'الحساب',
            ),
          ],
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
  });

  final LocalStore store;
  List<HarvestRecord> records;
  FarmSettings settings;
}
