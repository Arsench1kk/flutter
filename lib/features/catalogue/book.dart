import '../../core/api/json_fields.dart';
import 'edition.dart';

final class Book {
  const Book({
    required this.key,
    required this.title,
    this.author,
    this.year,
    this.edition,
  });

  factory Book.fromJson(Json json) => Book(
    key: readField('key', () {
      final raw = json['key'] as String;
      final key = raw.startsWith('/') ? raw : '/works/$raw';
      if (!RegExp(r'^/works/OL[0-9]+W$').hasMatch(key)) {
        throw const FormatException('expected Open Library work key');
      }
      return key;
    }),
    title: readField('title', () => json['title'] as String),
    author: readField('author_name', () {
      final authors = json['author_name'] as List<Object?>?;
      return authors == null || authors.isEmpty
          ? null
          : authors.first as String;
    }),
    year: readField(
      'first_publish_year',
      () => (json['first_publish_year'] as num?)?.toInt(),
    ),
    edition: readField('editions.docs', () {
      final editions = json['editions'] as Json?;
      final docs = editions?['docs'] as List<Object?>?;
      return docs == null || docs.isEmpty
          ? null
          : Edition.fromJson(docs.first as Json);
    }),
  );

  final String key;
  final String title;
  final String? author;
  final int? year;
  final Edition? edition;

  Book copyWith({
    String? key,
    String? title,
    String? author,
    int? year,
    Edition? edition,
  }) => Book(
    key: key ?? this.key,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    edition: edition ?? this.edition,
  );

  Json toJson() => {
    'key': key,
    'title': title,
    'author_name': author == null ? null : [author],
    'first_publish_year': year,
    'editions': edition == null
        ? null
        : {
            'docs': [edition?.toJson()],
          },
  };
}
