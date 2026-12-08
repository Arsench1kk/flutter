import '../../core/api/json_fields.dart';

final class Edition {
  const Edition({required this.key, required this.title});

  factory Edition.fromJson(Json json) => Edition(
    key: readField('key', () => json['key'] as String),
    title: readField('title', () => json['title'] as String),
  );

  final String key;
  final String title;

  Edition copyWith({String? key, String? title}) =>
      Edition(key: key ?? this.key, title: title ?? this.title);

  Json toJson() => {'key': key, 'title': title};
}
