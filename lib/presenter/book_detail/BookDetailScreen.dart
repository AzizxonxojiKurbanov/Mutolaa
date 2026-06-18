import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/presenter/audio_player/AudioPlayerScreen.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/presenter/library/FavoriteBooks.dart';
import 'package:mutolaa/presenter/pdf_reader/PdfReaderScreen.dart';
import 'package:mutolaa/utils/AppColors.dart';

class BookDetailScreen extends StatefulWidget {
  final BookUI book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: MyCol.background,
        body: SafeArea(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF171318), MyCol.background, MyCol.background],
                stops: [0, 0.36, 1],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth > 420
                    ? 24.0
                    : 20.0;
                final coverWidth = math.min(constraints.maxWidth * 0.42, 158.0);
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      14,
                      horizontalPadding,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _DetailHeader(book: book, coverWidth: coverWidth),
                        const SizedBox(height: 18),
                        _GenreChips(genres: book.genres),
                        const SizedBox(height: 16),
                        Text(
                          book.title,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                            height: 1.08,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          book.author,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF8F909B),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 26),
                        _ActionButtons(book: book),
                        const SizedBox(height: 22),
                        const _SectionTitle(title: 'About this book'),
                        const SizedBox(height: 12),
                        Text(
                          book.description,
                          style: const TextStyle(
                            color: Color(0xFF9B9CA7),
                            fontSize: 15,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailHeader extends StatelessWidget {
  final BookUI book;
  final double coverWidth;

  const _DetailHeader({required this.book, required this.coverWidth});

  @override
  Widget build(BuildContext context) {
    final coverHeight = coverWidth * 1.42;

    return SizedBox(
      height: coverHeight + 56,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: _CircleIconButton(
              icon: Icons.arrow_back,
              onTap: () => Navigator.of(context).pop(),
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: ValueListenableBuilder<Set<String>>(
              valueListenable: FavoriteBooks.ids,
              builder: (context, favoriteIds, child) {
                final isFavorite = favoriteIds.contains(book.id);

                return _CircleIconButton(
                  icon: isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  iconColor: isFavorite ? MyCol.primary : Colors.white,
                  onTap: () => FavoriteBooks.toggle(book),
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Hero(
              tag: book.heroTag,
              child: _BookCover(
                imageUrl: book.imageUrl,
                width: coverWidth,
                height: coverHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF14151B).withValues(alpha: 0.72),
      shape: const CircleBorder(side: BorderSide(color: Color(0xFF2A2B34))),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: iconColor, size: 22),
        ),
      ),
    );
  }
}

class _BookCover extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const _BookCover({
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }

          return _CoverPlaceholder(width: width, height: height);
        },
        errorBuilder: (context, error, stackTrace) {
          return _CoverPlaceholder(width: width, height: height);
        },
      ),
    );
  }
}

class _CoverPlaceholder extends StatelessWidget {
  final double width;
  final double height;

  const _CoverPlaceholder({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF252630), Color(0xFF111217)],
        ),
      ),
      child: const Icon(
        Icons.menu_book_outlined,
        color: Colors.white54,
        size: 42,
      ),
    );
  }
}

class _GenreChips extends StatelessWidget {
  final List<String> genres;

  const _GenreChips({required this.genres});

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 8,
      children: genres.map((genre) {
        final isPrimary = genre == genres.first;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          decoration: BoxDecoration(
            color: isPrimary
                ? const Color(0xFF2A1E48)
                : const Color(0xFF1B1C23),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isPrimary
                  ? const Color(0xFF513287)
                  : const Color(0xFF33343D),
            ),
          ),
          child: Text(
            genre,
            style: TextStyle(
              color: isPrimary
                  ? const Color(0xFFCBA8FF)
                  : const Color(0xFFA9AAB3),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  final BookUI book;

  const _ActionButtons({required this.book});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 60,
            child: ElevatedButton.icon(
              onPressed: () {
                if (book.audioUrl.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Audio fayl topilmadi.')),
                  );
                  return;
                }

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AudioPlayerScreen(book: book),
                  ),
                );
              },
              icon: const Icon(Icons.headphones_outlined, color: Colors.black),
              label: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Listen Now'),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: MyCol.primary,
                foregroundColor: Colors.black,
                elevation: 0,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: SizedBox(
            height: 60,
            child: OutlinedButton.icon(
              onPressed: () {
                if (book.pdfUrl.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PDF fayl topilmadi.')),
                  );
                  return;
                }

                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PdfReaderScreen(book: book),
                  ),
                );
              },
              icon: const Icon(Icons.menu_book_outlined),
              label: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('Read Book'),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF30313A)),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: const Color(0xFF1B1C22),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
