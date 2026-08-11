import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/transaction_model.dart';
import 'screens/categories_screen.dart';
import 'screens/history_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/summary_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // =====================================================
  // INITIALIZE HIVE
  // =====================================================

  await Hive.initFlutter();

  // =====================================================
  // REGISTER HIVE ADAPTERS
  // =====================================================

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TransactionTypeAdapter());
  }

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(TransactionModelAdapter());
  }

  // =====================================================
  // OPEN TRANSACTION BOX
  // =====================================================

  if (!Hive.isBoxOpen('transactions')) {
    await Hive.openBox<TransactionModel>(
      'transactions',
    );
  }

  // =====================================================
  // OPEN SETTINGS BOX
  // =====================================================

  if (!Hive.isBoxOpen('settings')) {
    await Hive.openBox(
      'settings',
    );
  }

  runApp(const ExpenseTrackerApp());
}

// =====================================================
// EXPENSE TRACKER APP
// =====================================================

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() =>
      _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState
    extends State<ExpenseTrackerApp> {
  late bool isDarkMode;

  late Box settingsBox;

  @override
  void initState() {
    super.initState();

    settingsBox = Hive.box('settings');

    // Load saved theme
    isDarkMode = settingsBox.get(
      'isDarkMode',
      defaultValue: false,
    );
  }

  // =====================================================
  // CHANGE THEME
  // =====================================================

  Future<void> changeTheme(bool value) async {
    await settingsBox.put(
      'isDarkMode',
      value,
    );

    if (!mounted) return;

    setState(() {
      isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',

      // =================================================
      // LIGHT THEME
      // =================================================

      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),

        scaffoldBackgroundColor:
        const Color(0xFFF7F9F7),

        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),

        cardTheme: const CardThemeData(
          elevation: 0,
          color: Colors.white,
        ),
      ),

      // =================================================
      // DARK THEME
      // =================================================

      darkTheme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.dark,
        ),

        scaffoldBackgroundColor:
        const Color(0xFF121212),

        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),

        cardTheme: const CardThemeData(
          elevation: 0,
          color: Color(0xFF1E1E1E),
        ),
      ),

      // =================================================
      // CURRENT THEME
      // =================================================

      themeMode: isDarkMode
          ? ThemeMode.dark
          : ThemeMode.light,

      // =================================================
      // HOME
      // =================================================

      home: MainNavigationScreen(
        isDarkMode: isDarkMode,
        onThemeChanged: changeTheme,
      ),
    );
  }
}

// =====================================================
// MAIN NAVIGATION
// =====================================================

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;

  final Future<void> Function(bool) onThemeChanged;

  const MainNavigationScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  // =====================================================
  // CHANGE TAB
  // =====================================================

  void changeTab(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ===================================================
    // SCREENS
    // ===================================================

    final List<Widget> screens = [
      const SummaryScreen(),

      const CategoriesScreen(),

      const HistoryScreen(),

      ProfileScreen(
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: screens,
      ),

      // =================================================
      // BOTTOM NAVIGATION
      // =================================================

      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: changeTab,

        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.dashboard_outlined,
            ),
            selectedIcon: Icon(
              Icons.dashboard,
            ),
            label: 'Summary',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.category_outlined,
            ),
            selectedIcon: Icon(
              Icons.category,
            ),
            label: 'Categories',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.receipt_long_outlined,
            ),
            selectedIcon: Icon(
              Icons.receipt_long,
            ),
            label: 'History',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.person_outline,
            ),
            selectedIcon: Icon(
              Icons.person,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}