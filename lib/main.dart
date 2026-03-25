import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'colors.dart';
import 'screens/home_screen.dart';
import 'screens/transactions_screen.dart';
import 'screens/budgets_screen.dart';
import 'screens/more_actions_screen.dart';
import 'widgets/core_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const BudgetLiteApp());
}

class BudgetLiteApp extends StatelessWidget {
  const BudgetLiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Budget Lite',
      theme: getLightTheme(),
      darkTheme: getDarkTheme(),
      themeMode: ThemeMode.system,
      home: const MainNavBar(),
    );
  }
}

class MainNavBar extends StatefulWidget {
  const MainNavBar({super.key});

  static final ValueNotifier<int> navIndexNotifier = ValueNotifier(0);

  @override
  State<MainNavBar> createState() => _MainNavBarState();
}

class _MainNavBarState extends State<MainNavBar> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    MainNavBar.navIndexNotifier.addListener(_onNavIndexChanged);
  }

  @override
  void dispose() {
    MainNavBar.navIndexNotifier.removeListener(_onNavIndexChanged);
    super.dispose();
  }

  void _onNavIndexChanged() {
    setState(() {
      _selectedIndex = MainNavBar.navIndexNotifier.value;
    });
  }

  final List<Widget> _screens = const [
    HomeScreen(),
    TransactionsScreen(),
    BudgetsScreen(),
    MoreActionsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: BoxDecoration(
        color: _getNavBarColor(context),
        boxShadow: [
          BoxShadow(
            color: AppColors.getShadowColor(context).withOpacity(0.15),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: NavigationBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            MainNavBar.navIndexNotifier.value = index;
          },
          animationDuration: const Duration(milliseconds: 400),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_rounded),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.payments_rounded),
              selectedIcon: Icon(Icons.payments_rounded),
              label: 'Transactions',
            ),
            NavigationDestination(
              icon: Icon(Icons.donut_small_rounded),
              selectedIcon: Icon(Icons.donut_small_rounded),
              label: 'Budgets',
            ),
            NavigationDestination(
              icon: Icon(Icons.more_horiz_rounded),
              selectedIcon: Icon(Icons.more_horiz_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }

  Color _getNavBarColor(BuildContext context) {
    return dynamicPastel(
      context,
      Theme.of(context).colorScheme.secondaryContainer,
      amountLight: 0.4,
      amountDark: 0.45,
    );
  }
}
