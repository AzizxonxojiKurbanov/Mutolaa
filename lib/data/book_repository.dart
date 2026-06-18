import 'package:mutolaa/data/natlib_book_source.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BookRepository {
  BookRepository({this.supabaseClient, NatlibBookSource? natlibSource})
    : _natlibSource = natlibSource ?? NatlibBookSource();

  final SupabaseClient? supabaseClient;
  final NatlibBookSource _natlibSource;

  SupabaseClient get _supabase => supabaseClient ?? SupabaseConfig.client;

  Future<List<BookUI>> fetchBooks() async {
    final loadedBooks = <BookUI>[];
    Object? supabaseError;
    Object? natlibError;

    if (SupabaseConfig.isConfigured) {
      try {
        loadedBooks.addAll(await _fetchSupabaseBooks());
      } catch (error) {
        supabaseError = error;
      }
    }

    try {
      loadedBooks.addAll(await _natlibSource.fetchBooks());
    } catch (error) {
      natlibError = error;
    }

    final uniqueBooks = <String, BookUI>{};
    for (final book in loadedBooks) {
      uniqueBooks[book.id] = book;
    }

    if (uniqueBooks.isNotEmpty) {
      return uniqueBooks.values.toList();
    }

    if (!SupabaseConfig.isConfigured) {
      return books;
    }

    throw BookLoadException(
      supabaseError: supabaseError,
      natlibError: natlibError,
    );
  }

  Future<List<BookUI>> _fetchSupabaseBooks() async {
    final rows = await _supabase.from('books').select().order('created_at');
    final mappedRows = rows
        .whereType<Map<String, dynamic>>()
        .map(_bookFromRow)
        .toList();

    return Future.wait(mappedRows);
  }

  Future<BookUI> _bookFromRow(Map<String, dynamic> row) async {
    final coverUrl = await _urlFor(
      path: _text(row['cover_path'] ?? row['coverPath'] ?? row['image_path']),
      url: _text(row['cover_url'] ?? row['coverUrl'] ?? row['image_url']),
    );
    final pdfUrl = await _urlFor(
      path: _text(row['pdf_path'] ?? row['pdfPath']),
      url: _text(row['pdf_url'] ?? row['pdfUrl']),
    );
    final audioUrl = await _urlFor(
      path: _text(row['audio_path'] ?? row['audioPath']),
      url: _text(row['audio_url'] ?? row['audioUrl']),
    );

    return BookUI.fromJson(
      row,
    ).copyWith(imageUrl: coverUrl, pdfUrl: pdfUrl, audioUrl: audioUrl);
  }

  Future<String> _urlFor({required String path, required String url}) async {
    if (url.isNotEmpty) {
      return url;
    }

    final storagePath = _normalizeStoragePath(path);
    if (storagePath.isEmpty) {
      return '';
    }

    return _supabase.storage
        .from(SupabaseConfig.booksBucket)
        .createSignedUrl(storagePath, 60 * 60);
  }

  String _normalizeStoragePath(String path) {
    var normalized = path.trim();

    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      return '';
    }

    final bucketPrefix = '${SupabaseConfig.booksBucket}/';
    if (normalized.startsWith(bucketPrefix)) {
      normalized = normalized.substring(bucketPrefix.length);
    }

    return normalized.replaceFirst(RegExp(r'^/+'), '');
  }

  String _text(Object? value) => value?.toString().trim() ?? '';
}

class BookLoadException implements Exception {
  final Object? supabaseError;
  final Object? natlibError;

  const BookLoadException({this.supabaseError, this.natlibError});

  @override
  String toString() {
    return 'Supabase: $supabaseError; Natlib: $natlibError';
  }
}
