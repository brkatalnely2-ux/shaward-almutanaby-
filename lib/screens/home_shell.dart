import 'package:flutter/material.dart';
import '../data/diwan_repository.dart';
import '../models/poem.dart';
import 'diwan_list_screen.dart';
import 'qafiyah_screen.dart';
import 'search_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  late final Future<List<Poem>> _poemsFuture;

  @override
  void initState() {
    super.initState();
    _poemsFuture = DiwanRepository.instance.loadPoems();
  }

  static const List<String> _titles = [
    'شوارد المتنبي',
    'التصنيف حسب القافية',
    'البحث في الديوان',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: FutureBuilder<List<Poem>>(
        future: _poemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'حدث خطأ أثناء تحميل بيانات الديوان:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final poems = snapshot.data ?? [];
          return IndexedStack(
            index: _selectedIndex,
            children: [
              DiwanListScreen(poems: poems),
              QafiyahScreen(poems: poems),
              SearchScreen(poems: poems),
            ],
          );
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'الديوان',
          ),
          NavigationDestination(
            icon: Icon(Icons.sort_by_alpha_outlined),
            selectedIcon: Icon(Icons.sort_by_alpha_rounded),
            label: 'القوافي',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search_rounded),
            label: 'البحث',
          ),
        ],
      ),
    );
  }
}
