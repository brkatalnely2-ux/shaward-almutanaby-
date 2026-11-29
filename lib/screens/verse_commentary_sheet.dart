import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/commentary_book.dart';
import '../models/poem.dart';
import '../models/verse.dart';
import '../theme/app_theme.dart';
import '../utils/arabic_text_utils.dart';

class VerseCommentaryScreen extends StatefulWidget {
  const VerseCommentaryScreen({
    super.key,
    required this.poem,
    required this.initialVerseIndex,
    this.showTashkeel = true,
  });

  final Poem poem;
  final int initialVerseIndex;
  final bool showTashkeel;

  @override
  State<VerseCommentaryScreen> createState() => _VerseCommentaryScreenState();
}

class _VerseCommentaryScreenState extends State<VerseCommentaryScreen> {
  late int _currentIndex;
  late CommentaryBookId _selectedBookId;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialVerseIndex;
    _selectedBookId = _pickDefaultBook(_verse);
  }

  CommentaryBookId _pickDefaultBook(Verse verse) {
    const preferredOrder = [
      CommentaryBookId.barquqi,
      CommentaryBookId.wahidi,
      CommentaryBookId.maarri,
      CommentaryBookId.ukbari,
      CommentaryBookId.jurjani,
      CommentaryBookId.ibnJinni,
    ];
    for (final id in preferredOrder) {
      final text = verse.commentaryFor(id);
      if (text != null && text.trim().isNotEmpty) {
        return id;
      }
    }
    return CommentaryBookId.ibnJinni;
  }

  Verse get _verse => widget.poem.verses[_currentIndex];

  CommentaryBook get _selectedBook => CommentaryBook.allBooks.firstWhere(
        (b) => b.id == _selectedBookId,
      );

  String _formatText(String text) =>
      widget.showTashkeel ? text : ArabicTextUtils.stripTashkeel(text);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppTheme.nightGold : AppTheme.primaryEmerald;
    final gold = isDark ? AppTheme.nightGold : AppTheme.antiqueGold;
    final rawCommentary = _verse.commentaryFor(_selectedBookId);
    final commentaryText = (rawCommentary != null && rawCommentary.isNotEmpty)
        ? rawCommentary
        : 'لم يُضف نص شرح هذا البيت في كتاب «${_selectedBook.title}» بعد. يمكنك اختيار كتاب آخر من الأعلى أو استيراد ملف الكتاب من الشاملة.';

    return Scaffold(
      appBar: AppBar(
        title: Text('شروح البيت (${_verse.number})'),
        actions: [
          IconButton(
            tooltip: 'نسخ الشرح',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              final copyText =
                  '${_verse.sadr}\n${_verse.ajuz}\n\n[${_selectedBook.title}]\n$commentaryText';
              Clipboard.setData(ClipboardData(text: copyText));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم نسخ البيت مع الشرح'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.14 : 0.08),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold.withValues(alpha: 0.35)),
            ),
            child: Column(
              children: [
                Text(
                  _formatText(_verse.sadr),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        height: 1.7,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatText(_verse.ajuz),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        height: 1.7,
                      ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _currentIndex > 0
                          ? () => setState(() => _currentIndex--)
                          : null,
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                      ),
                      label: const Text('البيت السابق'),
                    ),
                    Text(
                      '${_verse.number} / ${widget.poem.verseCount}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: gold,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    TextButton.icon(
                      onPressed: _currentIndex < widget.poem.verses.length - 1
                          ? () => setState(() => _currentIndex++)
                          : null,
                      icon: const Text('البيت التالي'),
                      label: const Icon(
                        Icons.arrow_back_ios_rounded,
                        size: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Icon(Icons.menu_book_rounded, size: 18, color: gold),
                const SizedBox(width: 8),
                Text(
                  'اختر كتاب الشرح:',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 64,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: CommentaryBook.allBooks.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final book = CommentaryBook.allBooks[index];
                final isSelected = book.id == _selectedBookId;
                final hasContent =
                    (_verse.commentaryFor(book.id)?.trim().isNotEmpty ?? false);
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => setState(() => _selectedBookId = book.id),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accent
                          : Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? accent
                            : gold.withValues(alpha: hasContent ? 0.45 : 0.2),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              book.shortTitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? (isDark ? Colors.black : Colors.white)
                                    : null,
                              ),
                            ),
                            if (hasContent) ...[
                              const SizedBox(width: 5),
                              Icon(
                                Icons.check_circle_rounded,
                                size: 14,
                                color: isSelected
                                    ? (isDark ? Colors.black : Colors.white)
                                    : accent,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 1),
                        Text(
                          book.deathYearHijri,
                          style: TextStyle(
                            fontSize: 10.5,
                            color: isSelected
                                ? (isDark
                                    ? Colors.black.withValues(alpha: 0.72)
                                    : Colors.white.withValues(alpha: 0.85))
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              child: Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: gold.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.auto_stories_rounded,
                              color: gold,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedBook.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${_selectedBook.author} (${_selectedBook.deathYearHijri})',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(color: gold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _selectedBook.methodology,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    height: 1.5,
                                  ),
                        ),
                      ),
                      const Divider(height: 24),
                      SelectableText(
                        commentaryText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16.5,
                              height: 1.9,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
