import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';

class NatlibBookSource {
  NatlibBookSource({http.Client? client}) : _client = client ?? http.Client();

  static const _baseUrl = 'https://media.natlib.uz';
  final http.Client _client;

  Future<List<BookUI>> fetchBooks({int page = 0, int size = 30}) async {
    final uri = Uri.parse('$_baseUrl/api/audio/search/freeAudios').replace(
      queryParameters: {
        'sort': 'createdAt,desc',
        'projection': 'customAudio',
        'page': page.toString(),
        'size': size.toString(),
        'price': '0',
      },
    );

    final response = await _client
        .get(uri, headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw NatlibException('Natlib API status: ${response.statusCode}');
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const NatlibException('Natlib API javobi noto\'g\'ri formatda.');
    }

    final embedded = decoded['_embedded'];
    final rawBooks = embedded is Map<String, dynamic>
        ? embedded['list']
        : decoded['content'];

    if (rawBooks is! List) {
      return const [];
    }

    return rawBooks
        .whereType<Map<String, dynamic>>()
        .map(_bookFromJson)
        .toList();
  }

  BookUI _bookFromJson(Map<String, dynamic> json) {
    final id = _text(json['id']);
    final title = _firstText([
      json['titleUz'],
      json['titleRu'],
      json['titleEn'],
      json['title'],
    ], fallback: 'Nomsiz kitob');
    final author = _peopleText(json['authors'], fallback: 'Noma\'lum muallif');
    final narrator = _peopleText(
      json['speakers'],
      fallback: 'Noma\'lum suxandon',
    );
    final category = _firstText([
      json['categoryText'],
      json['category'],
    ], fallback: 'Audiobook');
    final photoId = _text(json['photoId']);
    final audioItems = _mapList(json['audios']);
    final chapters = audioItems.map(_chapterFromJson).toList();
    final firstAudioUrl = chapters.isEmpty ? '' : chapters.first.audioUrl;
    final duration = _firstText([
      json['duration'],
      json['totalTime'],
      audioItems.isEmpty ? null : audioItems.first['duration'],
    ]);

    return BookUI(
      id: 'natlib-${id.isEmpty ? _slug(title) : id}',
      title: title,
      author: author,
      narrator: narrator,
      imageUrl: photoId.isEmpty ? '' : '$_baseUrl/file/get/$photoId',
      genres: [category],
      rating: _doubleValue(json['rating']),
      reviewCount: _intValue(json['reviewCount']),
      duration: duration,
      pages: 0,
      progress: 0,
      currentChapter: 1,
      totalChapters: chapters.isEmpty ? 1 : chapters.length,
      remainingTime: duration,
      description: _cleanDescription(
        _firstText([
          json['descriptionUz'],
          json['descriptionRu'],
          json['descriptionEn'],
          json['description'],
        ]),
      ),
      chapters: chapters,
      audioUrl: firstAudioUrl,
    );
  }

  BookChapterUI _chapterFromJson(Map<String, dynamic> json) {
    final audioId = _text(json['id']);

    return BookChapterUI(
      title: _firstText([
        json['titleUz'],
        json['titleRu'],
        json['titleEn'],
        json['title'],
      ], fallback: 'Audio'),
      duration: _firstText([json['duration'], json['time']]),
      audioUrl: audioId.isEmpty ? '' : '$_baseUrl/file/get/$audioId',
    );
  }

  List<Map<String, dynamic>> _mapList(Object? value) {
    if (value is! List) {
      return const [];
    }

    return value.whereType<Map<String, dynamic>>().toList();
  }

  String _peopleText(Object? value, {required String fallback}) {
    final people = _mapList(value)
        .map((person) => _text(person['name']))
        .where((name) => name.isNotEmpty)
        .toList();

    return people.isEmpty ? fallback : people.join(', ');
  }

  String _firstText(List<Object?> values, {String fallback = ''}) {
    for (final value in values) {
      final text = _text(value);
      if (text.isNotEmpty && text != '-') {
        return text;
      }
    }

    return fallback;
  }

  String _cleanDescription(String value) {
    return value
        .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  String _text(Object? value) => value?.toString().trim() ?? '';

  int _intValue(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(_text(value)) ?? 0;
  }

  double _doubleValue(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(_text(value)) ?? 0;
  }

  String _slug(String value) {
    final slug = value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'book' : slug;
  }
}

class NatlibException implements Exception {
  final String message;

  const NatlibException(this.message);

  @override
  String toString() => message;
}
