import 'package:flutter/material.dart';
import '../data/diwan_repository.dart';
import '../models/poem.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_text_utils.dart';
import 'poem_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.poems});

  final List<Poem> poems;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  List<SearchMatch> _results = [];
  bool _searching = false;
  int _searchTicket = 0;

  static const List<String> _suggestedWords = [
    'الخيل',
    'السيف',
    'العزم',
    'الدهر',
    'عيد',
    'القلب',
    'الزمان',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String value) async {
    final ticket = ++_searchTicket;
    setState(() {
      _query = value;
      _searching = value.trim().isNotEmpty;
    });

    if (value.trim().isEmpty) {
      setState(() {
        _results = [];
        _searching = false;
      });
      return;
    }

    final matches = await DiwanRepository.instance
        .searchVersesAsync(widget.poems, value);
    if (!mounted || ticket != _searchTicket) return;
    setState(() {
      _results = matches;
      _searching = false;
    });
  }

  void _setQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    _runSearch(value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onChanged: _runSearch,
            decoration: InputDecoration(
              hintText: 'ابحث عن كلمة في جميع قصائد الديوان...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () => _setQuery(''),
                    )
                  : null,
            ),
          ),
        ),
        if (_query.trim().isEmpty)
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  Icon(
                    Icons.manage_search_rounded,
                    size: 56,
                    color: gold.withValues(alpha: 0.75),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'البحث الشامل في الديوان',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اكتب أي كلمة دون الحاجة للتشكيل أو الهمزات، وسيُظهر التطبيق كل الأبيات التي وردت فيها مع إمكانية فتح القصيدة وشروح البيت مباشرة.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.6,
                        ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: _suggestedWords
                        .map(
                          (word) => ActionChip(
                            label: Text(word),
                            avatar: Icon(
                              Icons.search_rounded,
                              size: 16,
                              color: accent,
                            ),
                            onPressed: () => _setQuery(word),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  _searching
                      ? 'جارٍ البحث...'
                      : 'عدد النتائج: ${_results.length} بيت',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: gold,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _searching
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? Center(
                        child: Text(
                          'لم يُعثر على أبيات تحتوي على «$_query».',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final match = _results[index];
                          final baseStyle = Theme.of(context)
                              .textTheme
                              .bodyLarge!
                              .copyWith(fontSize: 16.5, height: 1.75);
                          final highlightStyle = baseStyle.copyWith(
                            backgroundColor: isDark
                                ? AppTheme.nightGold.withValues(alpha: 0.35)
                                : AppTheme.antiqueGold.withValues(alpha: 0.28),
                            color: isDark
                                ? Colors.white
                                : AppTheme.primaryEmerald,
                            fontWeight: FontWeight.w800,
                          );

                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PoemDetailScreen(
                                      poem: match.poem,
                                      highlightVerseNumber: match.verse.number,
                                      searchQuery: _query,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            match.poem.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium
                                                ?.copyWith(
                                                  color: accent,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${match.poem.qafiyahName} • بيت ${match.verse.number}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(color: gold),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 16),
                                    RichText(
                                      textAlign: TextAlign.center,
                                      text:
                                          ArabicTextUtils.buildHighlightedSpan(
                                        originalText: match.verse.sadr,
                                        query: _query,
                                        baseStyle: baseStyle,
                                        highlightStyle: highlightStyle,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    RichText(
                                      textAlign: TextAlign.center,
                                      text:
                                          ArabicTextUtils.buildHighlightedSpan(
                                        originalText: match.verse.ajuz,
                                        query: _query,
                                        baseStyle: baseStyle,
                                        highlightStyle: highlightStyle,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ],
    );
  }
}
