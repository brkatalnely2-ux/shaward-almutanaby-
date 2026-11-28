import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/diwan_repository.dart';
import '../models/poem.dart';
import '../models/verse.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_text_utils.dart';
import 'verse_commentary_sheet.dart';

class PoemDetailScreen extends StatefulWidget {
  const PoemDetailScreen({
    super.key,
    required this.poem,
    this.highlightVerseNumber,
    this.searchQuery,
  });

  final Poem poem;
  final int? highlightVerseNumber;
  final String? searchQuery;

  @override
  State<PoemDetailScreen> createState() => _PoemDetailScreenState();
}

class _PoemDetailScreenState extends State<PoemDetailScreen> {
  double _fontSize = 19.0;
  bool _showTashkeel = true;
  List<Verse>? _verses;
  bool _loading = true;
  final Map<int, GlobalKey> _verseKeys = {};

  @override
  void initState() {
    super.initState();
    _loadVerses();
  }

  Future<void> _loadVerses() async {
    final loaded = await DiwanRepository.instance.loadVersesForPoem(widget.poem);
    if (!mounted) return;
    for (final v in loaded) {
      _verseKeys[v.number] = GlobalKey();
    }
    setState(() {
      _verses = loaded;
      _loading = false;
    });
    if (widget.highlightVerseNumber != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final key = _verseKeys[widget.highlightVerseNumber];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 400),
            alignment: 0.25,
          );
        }
      });
    }
  }

  String _displayText(String text) =>
      _showTashkeel ? text : ArabicTextUtils.stripTashkeel(text);

  void _showVerseActionSheet(BuildContext context, int verseIndex) {
    final verses = _verses ?? const [];
    if (verseIndex < 0 || verseIndex >= verses.length) return;
    final verse = verses[verseIndex];
    final fullPoem = widget.poem.copyWith(verses: verses);
    final availableCount = verse.commentaries.length;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'البيت ${verse.number} — ${widget.poem.qafiyahName}',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: gold,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: gold.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _displayText(verse.sadr),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _displayText(verse.ajuz),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => VerseCommentaryScreen(
                            poem: fullPoem,
                            initialVerseIndex: verseIndex,
                            showTashkeel: _showTashkeel,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(
                      availableCount > 0
                          ? 'شرح البيت ($availableCount من 6 كتب متوفرة)'
                          : 'شرح البيت (اختر من 6 كتب)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      Clipboard.setData(
                        ClipboardData(text: '${verse.sadr}\n${verse.ajuz}'),
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم نسخ البيت إلى الحافظة'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('نسخ البيت'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHemistichText(
    BuildContext context,
    String rawText, {
    required bool isHighlightedVerse,
  }) {
    final text = _displayText(rawText);
    final baseStyle = Theme.of(context).textTheme.bodyLarge!.copyWith(
          fontSize: _fontSize,
          fontWeight: FontWeight.w600,
          height: 1.8,
        );

    if (isHighlightedVerse &&
        widget.searchQuery != null &&
        widget.searchQuery!.trim().isNotEmpty) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return RichText(
        textAlign: TextAlign.center,
        text: ArabicTextUtils.buildHighlightedSpan(
          originalText: text,
          query: widget.searchQuery!,
          baseStyle: baseStyle,
          highlightStyle: baseStyle.copyWith(
            backgroundColor: isDark
                ? AppTheme.nightGold.withValues(alpha: 0.35)
                : AppTheme.antiqueGold.withValues(alpha: 0.3),
            color: isDark ? Colors.white : AppTheme.primaryEmerald,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
    }

    return Text(
      text,
      textAlign: TextAlign.center,
      style: baseStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;
    final verses = _verses ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.poem.qafiyahName),
        actions: [
          IconButton(
            tooltip: _showTashkeel ? 'إخفاء التشكيل' : 'إظهار التشكيل',
            icon: Icon(
              _showTashkeel
                  ? Icons.spellcheck_rounded
                  : Icons.text_fields_rounded,
            ),
            onPressed: () => setState(() => _showTashkeel = !_showTashkeel),
          ),
          IconButton(
            tooltip: 'تصغير الخط',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: _fontSize > 14
                ? () => setState(() => _fontSize -= 2)
                : null,
          ),
          IconButton(
            tooltip: 'تكبير الخط',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: _fontSize < 30
                ? () => setState(() => _fontSize += 2)
                : null,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                children: [
                  Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Text(
                            _displayText(widget.poem.title),
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.poem.occasion,
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.color
                                      ?.withValues(alpha: 0.78),
                                  height: 1.5,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Chip(
                                label: Text(widget.poem.qafiyahName),
                                visualDensity: VisualDensity.compact,
                              ),
                              Chip(
                                label: Text('${verses.length} بيتاً'),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded, size: 18, color: accent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'اضغط على أي بيت لإظهار خيار الشرح واختيار كتاب الشرح',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...List.generate(verses.length, (index) {
                    final Verse verse = verses[index];
                    final isHighlighted =
                        widget.highlightVerseNumber == verse.number;

                    return Card(
                      key: _verseKeys[verse.number],
                      margin: const EdgeInsets.only(bottom: 10),
                      color: isHighlighted
                          ? accent.withValues(alpha: isDark ? 0.16 : 0.07)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: isHighlighted
                              ? accent
                              : gold.withValues(alpha: 0.22),
                          width: isHighlighted ? 1.5 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => _showVerseActionSheet(context, index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: gold.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${verse.number}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: gold,
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        'الشرح',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: accent.withValues(alpha: 0.85),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.menu_book_outlined,
                                        size: 15,
                                        color: accent.withValues(alpha: 0.85),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _buildHemistichText(
                                context,
                                verse.sadr,
                                isHighlightedVerse: isHighlighted,
                              ),
                              const SizedBox(height: 4),
                              _buildHemistichText(
                                context,
                                verse.ajuz,
                                isHighlightedVerse: isHighlighted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}
