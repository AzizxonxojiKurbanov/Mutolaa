import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/data/book_repository.dart';
import 'package:mutolaa/presenter/book_detail/BookDetailScreen.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/presenter/library/FavoriteBooks.dart';
import 'package:mutolaa/utils/AppColors.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: MyCol.background,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: MyCol.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Library',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your favorite books',
                style: TextStyle(color: Color(0xFF8F909B), fontSize: 14),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: FutureBuilder<List<BookUI>>(
                  future: BookRepository().fetchBooks(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: MyCol.primary),
                      );
                    }

                    if (snapshot.hasError) {
                      return const _LibraryMessage(
                        message: 'Kitoblarni yuklab bo\'lmadi.',
                      );
                    }

                    final loadedBooks = snapshot.data ?? const <BookUI>[];

                    return ValueListenableBuilder<Set<String>>(
                      valueListenable: FavoriteBooks.ids,
                      builder: (context, favoriteIds, child) {
                        final favoriteBooks = loadedBooks
                            .where((book) => favoriteIds.contains(book.id))
                            .toList();

                        if (favoriteBooks.isEmpty) {
                          return const _EmptyLibrary();
                        }

                        return GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: favoriteBooks.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 16,
                                mainAxisSpacing: 16,
                                childAspectRatio: 0.65,
                              ),
                          itemBuilder: (context, index) {
                            final book = favoriteBooks[index];

                            return GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        BookDetailScreen(book: book),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.network(
                                        book.imageUrl,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return Container(
                                                width: double.infinity,
                                                color: const Color(0xFF1B1C23),
                                                child: const Icon(
                                                  Icons.menu_book_outlined,
                                                  color: Colors.white54,
                                                ),
                                              );
                                            },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    book.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LibraryMessage extends StatelessWidget {
  final String message;

  const _LibraryMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white70, fontSize: 15),
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: MyCol.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border_rounded,
              color: MyCol.primary,
              size: 42,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No favorite books yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bookmark books to see them here',
            style: TextStyle(color: Color(0xFF8F909B), fontSize: 14),
          ),
        ],
      ),
    );
  }
}
