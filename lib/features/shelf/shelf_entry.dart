import '../../core/api/json_fields.dart';

final class ShelfEntry {
  const ShelfEntry({
    required this.id,
    required this.workKey,
    required this.title,
    required this.status,
    required this.pagesRead,
    required this.targetDate,
    required this.review,
  });

  factory ShelfEntry.fromJson(Json json) => ShelfEntry(
    id: readField('id', () => json['id'] as String),
    workKey: readField('workKey', () => json['workKey'] as String),
    title: readField('title', () => json['title'] as String),
    status: readField('status', () {
      final value = json['status'] as String;
      if (!statuses.contains(value)) {
        throw const FormatException('unknown reading status');
      }
      return value;
    }),
    pagesRead: readField('pagesRead', () => (json['pagesRead'] as num).toInt()),
    targetDate: readField(
      'targetDate',
      () => DateTime.parse(json['targetDate'] as String),
    ),
    review: readField('review', () => json['review'] as String),
  );

  static const statuses = ['Want to read', 'Reading', 'Finished'];

  final String id;
  final String workKey;
  final String title;
  final String status;
  final int pagesRead;
  final DateTime targetDate;
  final String review;

  bool get finished => status == 'Finished';

  ShelfEntry copyWith({
    String? id,
    String? workKey,
    String? title,
    String? status,
    int? pagesRead,
    DateTime? targetDate,
    String? review,
  }) => ShelfEntry(
    id: id ?? this.id,
    workKey: workKey ?? this.workKey,
    title: title ?? this.title,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    targetDate: targetDate ?? this.targetDate,
    review: review ?? this.review,
  );

  Json toJson() => {
    'id': id,
    'workKey': workKey,
    'title': title,
    'status': status,
    'pagesRead': pagesRead,
    'targetDate': targetDate.toIso8601String(),
    'review': review,
  };
}
