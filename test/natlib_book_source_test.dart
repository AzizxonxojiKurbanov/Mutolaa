import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mutolaa/data/natlib_book_source.dart';

void main() {
  test('maps Natlib books, cover and audio URLs', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/api/audio/search/freeAudios');
      expect(request.url.queryParameters['price'], '0');

      final body = jsonEncode({
        '_embedded': {
          'list': [
            {
              'id': 'book-1',
              'titleUz': 'Sinov kitobi',
              'authors': [
                {'name': 'Sinov muallifi'},
              ],
              'speakers': [
                {'name': 'Sinov suxandoni'},
              ],
              'categoryText': 'Badiiy adabiyot',
              'photoId': 'cover-1',
              'descriptionUz': '<p>Kitob tavsifi</p>',
              'audios': [
                {'id': 'audio-1', 'titleUz': 'Birinchi bob', 'duration': '12m'},
              ],
            },
          ],
        },
      });

      return http.Response.bytes(utf8.encode(body), 200);
    });

    final books = await NatlibBookSource(client: client).fetchBooks();
    final book = books.single;

    expect(book.id, 'natlib-book-1');
    expect(book.title, 'Sinov kitobi');
    expect(book.author, 'Sinov muallifi');
    expect(book.narrator, 'Sinov suxandoni');
    expect(book.imageUrl, 'https://media.natlib.uz/file/get/cover-1');
    expect(book.audioUrl, 'https://media.natlib.uz/file/get/audio-1');
    expect(book.pdfUrl, isEmpty);
    expect(book.chapters.single.title, 'Birinchi bob');
  });
}
