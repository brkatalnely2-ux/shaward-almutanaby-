import 'verse.dart';

class Poem {
  const Poem({
    required this.id,
    required this.title,
    required this.qafiyah,
    required this.qafiyahName,
    required this.bahr,
    required this.category,
    required this.occasion,
    required this.verses,
    int? verseCount,
  }) : _verseCount = verseCount;

  final String id;
  final String title;
  final String qafiyah;
  final String qafiyahName;
  final String bahr;
  final String category;
  final String occasion;
  final List<Verse> verses;
  final int? _verseCount;

  int get verseCount => _verseCount ?? verses.length;

  Poem copyWith({List<Verse>? verses}) {
    return Poem(
      id: id,
      title: title,
      qafiyah: qafiyah,
      qafiyahName: qafiyahName,
      bahr: bahr,
      category: category,
      occasion: occasion,
      verses: verses ?? this.verses,
      verseCount: verses?.length ?? _verseCount,
    );
  }

  factory Poem.fromJson(Map<String, dynamic> json) {
    final rawVerses = json['verses'] as List<dynamic>? ?? [];
    return Poem(
      id: json['id'] as String,
      title: json['title'] as String,
      qafiyah: json['qafiyah'] as String,
      qafiyahName: json['qafiyahName'] as String,
      bahr: json['bahr'] as String,
      category: json['category'] as String,
      occasion: json['occasion'] as String,
      verses: rawVerses
          .map((e) => Verse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  factory Poem.fromDbMap(Map<String, Object?> map) {
    return Poem(
      id: map['id'] as String,
      title: map['title'] as String,
      qafiyah: map['qafiyah'] as String,
      qafiyahName: map['qafiyah_name'] as String,
      bahr: map['bahr'] as String,
      category: map['category'] as String,
      occasion: map['occasion'] as String,
      verses: const [],
      verseCount: map['verse_count'] as int,
    );
  }
}
