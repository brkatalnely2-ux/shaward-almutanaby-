import 'package:flutter/material.dart';
import '../models/poem.dart';
import '../theme/app_theme.dart';
import '../widgets/poem_card.dart';
import 'poem_detail_screen.dart';

class DiwanListScreen extends StatefulWidget {
  const DiwanListScreen({super.key, required this.poems});

  final List<Poem> poems;

  @override
  State<DiwanListScreen> createState() => _DiwanListScreenState();
}

class _DiwanListScreenState extends State<DiwanListScreen> {
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;

    final categories = <String>{
      'الكل',
      ...widget.poems.map((p) => p.category),
    }.toList();

    final filteredPoems = _selectedCategory == 'الكل'
        ? widget.poems
        : widget.poems.where((p) => p.category == _selectedCategory).toList();

    final totalVerses =
        widget.poems.fold<int>(0, (sum, p) => sum + p.verseCount);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1F3830), const Color(0xFF182420)]
                    : [AppTheme.primaryEmerald, const Color(0xFF286653)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: gold.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ديوان أبي الطيب المتنبي',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'قراءة الديوان مع 6 شروح كبرى: البرقوقي، والواحدي، ومعجز أحمد للمعري، والتبيان للعكبري، وشرح الجرجاني، والفسر لابن جني.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _StatPill(
                      icon: Icons.auto_stories_rounded,
                      label: '${widget.poems.length} قصائد',
                    ),
                    const SizedBox(width: 8),
                    _StatPill(
                      icon: Icons.format_quote_rounded,
                      label: '$totalVerses بيتاً',
                    ),
                    const SizedBox(width: 8),
                    const _StatPill(
                      icon: Icons.library_books_rounded,
                      label: '6 شروح',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final selected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: accent.withValues(alpha: 0.2),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final poem = filteredPoems[index];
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
            childCount: filteredPoems.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFFF3D59B)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
