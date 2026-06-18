import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/data/book_repository.dart';
import 'package:mutolaa/presenter/book_detail/BookDetailScreen.dart';
import 'package:mutolaa/presenter/home/widgets/Category.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/utils/AppColors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _selectedCategory;
  late final BookRepository _repository;
  late Future<List<BookUI>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _repository = BookRepository();
    _booksFuture = _repository.fetchBooks();
  }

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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Home",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: FutureBuilder<List<BookUI>>(
                  future: _booksFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: MyCol.primary),
                      );
                    }

                    if (snapshot.hasError) {
                      return _StateMessage(
                        message: 'Kitoblarni yuklab bo\'lmadi.',
                        onRetry: _reloadBooks,
                      );
                    }

                    final loadedBooks = snapshot.data ?? const <BookUI>[];
                    if (loadedBooks.isEmpty) {
                      return _StateMessage(
                        message: 'Kitoblar topilmadi.',
                        onRetry: _reloadBooks,
                      );
                    }

                    final categoryNames = loadedBooks
                        .expand((book) => book.genres)
                        .map((genre) => genre.trim())
                        .where((genre) => genre.isNotEmpty)
                        .toSet()
                        .toList();
                    final selectedCategory =
                        categoryNames.contains(_selectedCategory)
                        ? _selectedCategory
                        : null;
                    final visibleBooks = selectedCategory == null
                        ? loadedBooks
                        : loadedBooks
                              .where(
                                (book) => book.genres.any(
                                  (genre) =>
                                      genre.toLowerCase() ==
                                      selectedCategory.toLowerCase(),
                                ),
                              )
                              .toList();
                    final categoryItems = <CategoryUI>[
                      CategoryUI(title: 'Barchasi'),
                      ...categoryNames.map((title) => CategoryUI(title: title)),
                    ];

                    return Column(
                      children: [
                        SizedBox(
                          height: 35,
                          child: ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            scrollDirection: Axis.horizontal,
                            itemCount: categoryItems.length,
                            itemBuilder: (context, index) {
                              final category = categoryItems[index];
                              final isSelected = index == 0
                                  ? selectedCategory == null
                                  : category.title == selectedCategory;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = index == 0
                                        ? null
                                        : category.title;
                                  });
                                },
                                child: Category(
                                  categoryUI: category,
                                  isSelected: isSelected,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: RefreshIndicator(
                            color: MyCol.primary,
                            onRefresh: _reloadBooks,
                            child: GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              itemCount: visibleBooks.length,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 16,
                                    mainAxisSpacing: 16,
                                    childAspectRatio: 0.56,
                                  ),
                              itemBuilder: (context, index) {
                                final book = visibleBooks[index];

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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Hero(
                                            tag: book.heroTag,
                                            child: Image.network(
                                              book.imageUrl,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stackTrace) {
                                                    return Container(
                                                      width: double.infinity,
                                                      color: const Color(
                                                        0xFF1B1C23,
                                                      ),
                                                      child: const Icon(
                                                        Icons
                                                            .menu_book_outlined,
                                                        color: Colors.white54,
                                                      ),
                                                    );
                                                  },
                                            ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 8),

                                      if (book.genres.isNotEmpty)
                                        Text(
                                          book.genres.first,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: MyCol.primary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),

                                      const SizedBox(height: 3),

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
                            ),
                          ),
                        ),
                      ],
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

  Future<void> _reloadBooks() async {
    setState(() {
      _booksFuture = _repository.fetchBooks();
    });

    await _booksFuture;
  }
}

class _StateMessage extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _StateMessage({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Qayta urinish')),
        ],
      ),
    );
  }
}
