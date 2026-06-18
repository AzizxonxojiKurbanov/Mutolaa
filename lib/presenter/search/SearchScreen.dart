import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/data/book_repository.dart';
import 'package:mutolaa/presenter/book_detail/BookDetailScreen.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/utils/AppColors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  late final Future<List<BookUI>> _booksFuture;

  @override
  void initState() {
    super.initState();
    _booksFuture = BookRepository().fetchBooks();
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (value) {
                  setState(() {
                    _query = value;
                  });
                },
                cursorColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search books or authors',
                  hintStyle: const TextStyle(color: Color(0xFF8F909B)),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF8F909B),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF161616),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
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
                      return const _SearchMessage(
                        message: 'Kitoblarni yuklab bo\'lmadi.',
                      );
                    }

                    final filteredBooks = _filterBooks(
                      snapshot.data ?? const <BookUI>[],
                    );

                    if (filteredBooks.isEmpty) {
                      return const _SearchMessage(message: 'Kitob topilmadi.');
                    }

                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredBooks.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final book = filteredBooks[index];

                        return _SearchBookTile(book: book);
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

  List<BookUI> _filterBooks(List<BookUI> source) {
    final query = _query.toLowerCase().trim();
    if (query.isEmpty) {
      return source;
    }

    return source.where((book) {
      return book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
    }).toList();
  }
}

class _SearchMessage extends StatelessWidget {
  final String message;

  const _SearchMessage({required this.message});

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

class _SearchBookTile extends StatelessWidget {
  final BookUI book;

  const _SearchBookTile({required this.book});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF121319),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF252631)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                book.imageUrl,
                width: 58,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 58,
                    height: 82,
                    color: const Color(0xFF1B1C23),
                    child: const Icon(
                      Icons.menu_book_outlined,
                      color: Colors.white54,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8F909B),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${book.duration} • ${book.pages} pages',
                    style: const TextStyle(
                      color: MyCol.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
