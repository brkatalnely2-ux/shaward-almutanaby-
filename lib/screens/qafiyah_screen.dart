import 'package:flutter/material.dart';
import '../data/diwan_repository.dart';
import '../models/poem.dart';
import '../theme/app_theme.dart';
import '../widgets/poem_card.dart';
import 'poem_detail_screen.dart';

class QafiyahScreen extends StatefulWidget {
  const QafiyahScreen({super.key, required this.poems});

  final List<Poem> poems;

  @override
  State<QafiyahScreen> createState() => _QafiyahScreenState();
}

class _QafiyahScreenState extends State<QafiyahScreen> {
  String? _selectedLetter;

  @override
  Widget build(BuildContext context) {
    final groups = DiwanRepository.instance.groupByQafiyah(widget.poems);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;

    if (groups.isEmpty) {
      return const Center(child: Text('لا توجد قصائد مصنفة حالياً.'));
    }

    final activeLetter = _selectedLetter ?? groups.first.letter;
    final activeGroup = groups.firstWhere(
      (g) => g.letter == activeLetter,
      orElse: () => groups.first,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            'اختر حرف القافية لتصفح قصائده:',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        SizedBox(
          height: 96,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: groups.length,
            separatorBuilder: (context, index) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final group = groups[index];
              final isSelected = group.letter == activeGroup.letter;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => setState(() => _selectedLetter = group.letter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 74,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accent
                        : Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? accent
                          : gold.withValues(alpha: 0.35),
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        group.letter,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: isSelected
                              ? (isDark ? Colors.black : Colors.white)
                              : accent,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${group.poems.length} قصيدة',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? (isDark
                                  ? Colors.black.withValues(alpha: 0.78)
                                  : Colors.white.withValues(alpha: 0.9))
                              : gold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: Row(
            children: [
              Icon(Icons.bookmarks_rounded, size: 18, color: gold),
              const SizedBox(width: 8),
              Text(
                '${activeGroup.name} (${activeGroup.poems.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: activeGroup.poems.length,
            itemBuilder: (context, index) {
              final poem = activeGroup.poems[index];
              return PoemCard(
                poem: poem,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PoemDetailScreen(poem: poem),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
