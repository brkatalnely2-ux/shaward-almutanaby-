import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/poem.dart';
import '../models/verse.dart';
import '../utils/arabic_text_utils.dart';

class SearchMatch {
  const SearchMatch({
    required this.poem,
    required this.verse,
  });

  final Poem poem;
  final Verse verse;
}

class QafiyahGroup {
  const QafiyahGroup({
    required this.letter,
    required this.name,
    required this.poems,
  });

  final String letter;
  final String name;
  final List<Poem> poems;
}

class DiwanRepository {
  DiwanRepository._();

  static final DiwanRepository instance = DiwanRepository._();

  static const String _dbFileName = 'diwan_mutanabbi_v9.db';

  static const List<String> arabicAlphabetOrder = [
    'ء', 'ا', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش',
    'ص', 'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
  ];

  Database? _db;
  bool _useJsonFallback = false;
  List<Poem>? _cachedPoems;
  final Map<String, List<Verse>> _versesCache = {};

  Future<Database?> _openDatabase() async {
    if (_db != null) return _db;
    if (_useJsonFallback) return null;

    try {
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, _dbFileName);
      final file = File(dbPath);

      if (!await file.exists()) {
        await file.parent.create(recursive: true);
        final byteData = await rootBundle.load('assets/data/diwan.db');
        final bytes = byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        );
        await file.writeAsBytes(bytes, flush: true);
      }

      _db = await openDatabase(dbPath, readOnly: true);
      return _db;
    } catch (_) {
      // Fallback to bundled JSON in test environments without native sqflite.
      _useJsonFallback = true;
      return null;
    }
  }

  Future<List<Poem>> loadPoems() async {
    if (_cachedPoems != null) return _cachedPoems!;

    final db = await _openDatabase();
    if (db != null) {
      final rows = await db.query('poems', orderBy: 'id ASC');
      _cachedPoems = rows.map(Poem.fromDbMap).toList();
      return _cachedPoems!;
    }

    final jsonString =
        await rootBundle.loadString('assets/data/diwan_data.json');
    final decoded = json.decode(jsonString) as Map<String, dynamic>;
    final rawPoems = decoded['poems'] as List<dynamic>? ?? [];
    _cachedPoems = rawPoems
        .map((e) => Poem.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cachedPoems!;
  }

  Future<List<Verse>> loadVersesForPoem(Poem poem) async {
    if (poem.verses.isNotEmpty) return poem.verses;
    if (_versesCache.containsKey(poem.id)) return _versesCache[poem.id]!;

    final db = await _openDatabase();
    if (db != null) {
      final rows = await db.query(
        'verses',
        where: 'poem_id = ?',
        whereArgs: [poem.id],
        orderBy: 'verse_number ASC',
      );
      final verses = rows.map(_verseFromDbMap).toList();
      _versesCache[poem.id] = verses;
      return verses;
    }

    return poem.verses;
  }

  Verse _verseFromDbMap(Map<String, Object?> row) {
    final commentaries = <String, String>{};
    for (final key in [
      'barquqi',
      'ibn_jinni',
      'ukbari',
      'wahidi',
      'maarri',
      'jurjani',
    ]) {
      final val = row[key] as String?;
      if (val != null && val.trim().isNotEmpty) {
        commentaries[key] = val.trim();
      }
    }
    return Verse(
      number: row['verse_number'] as int,
      sadr: row['sadr'] as String,
      ajuz: row['ajuz'] as String,
      commentaries: commentaries,
    );
  }

  List<QafiyahGroup> groupByQafiyah(List<Poem> poems) {
    final map = <String, List<Poem>>{};
    final names = <String, String>{};

    for (final poem in poems) {
      map.putIfAbsent(poem.qafiyah, () => []).add(poem);
      names[poem.qafiyah] = poem.qafiyahName;
    }

    final groups = map.entries
        .map(
          (entry) => QafiyahGroup(
            letter: entry.key,
            name: names[entry.key] ?? 'قافية ${entry.key}',
            poems: entry.value,
          ),
        )
        .toList();

    groups.sort((a, b) {
      final idxA = arabicAlphabetOrder.indexOf(a.letter);
      final idxB = arabicAlphabetOrder.indexOf(b.letter);
      if (idxA == -1 && idxB == -1) return a.letter.compareTo(b.letter);
      if (idxA == -1) return 1;
      if (idxB == -1) return -1;
      return idxA.compareTo(idxB);
    });

    return groups;
  }

  Future<List<SearchMatch>> searchVersesAsync(
    List<Poem> poems,
    String query,
  ) async {
    final normalizedQuery = ArabicTextUtils.normalizeForSearch(query);
    if (normalizedQuery.isEmpty) return [];

    final db = await _openDatabase();
    if (db != null) {
      final rows = await db.rawQuery(
        '''
        SELECT v.verse_number, v.sadr, v.ajuz,
               v.ibn_jinni, v.ukbari, v.wahidi, v.maarri, v.jurjani, v.barquqi,
               p.id AS p_id, p.title AS p_title, p.qafiyah AS p_qafiyah,
               p.qafiyah_name AS p_qafiyah_name, p.bahr AS p_bahr,
               p.category AS p_category, p.occasion AS p_occasion,
               p.verse_count AS p_verse_count
        FROM verses v
        INNER JOIN poems p ON p.id = v.poem_id
        WHERE v.normalized_text LIKE ?
        ORDER BY p.id ASC, v.verse_number ASC
        LIMIT 200
        ''',
        ['%$normalizedQuery%'],
      );

      return rows.map((row) {
        final poem = Poem(
          id: row['p_id'] as String,
          title: row['p_title'] as String,
          qafiyah: row['p_qafiyah'] as String,
          qafiyahName: row['p_qafiyah_name'] as String,
          bahr: row['p_bahr'] as String,
          category: row['p_category'] as String,
          occasion: row['p_occasion'] as String,
          verses: const [],
          verseCount: row['p_verse_count'] as int,
        );
        return SearchMatch(poem: poem, verse: _verseFromDbMap(row));
      }).toList();
    }

    // Fallback in-memory search (JSON mode)
    final matches = <SearchMatch>[];
    for (final poem in poems) {
      for (final verse in poem.verses) {
        final normSadr = ArabicTextUtils.normalizeForSearch(verse.sadr);
        final normAjuz = ArabicTextUtils.normalizeForSearch(verse.ajuz);
        if (normSadr.contains(normalizedQuery) ||
            normAjuz.contains(normalizedQuery)) {
          matches.add(SearchMatch(poem: poem, verse: verse));
        }
      }
    }
    return matches;
  }
}
