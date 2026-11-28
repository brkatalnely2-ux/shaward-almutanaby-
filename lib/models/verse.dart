import 'commentary_book.dart';

class Verse {
  const Verse({
    required this.number,
    required this.sadr,
    required this.ajuz,
    required this.commentaries,
  });

  final int number;
  final String sadr;
  final String ajuz;
  final Map<String, String> commentaries;

  String get fullText => '$sadr   $ajuz';

  String? commentaryFor(CommentaryBookId bookId) => commentaries[bookId.key];

  factory Verse.fromJson(Map<String, dynamic> json) {
    final rawCommentaries = json['commentaries'] as Map<String, dynamic>? ?? {};
    return Verse(
      number: json['number'] as int,
      sadr: json['sadr'] as String,
      ajuz: json['ajuz'] as String,
      commentaries: rawCommentaries.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }
}
