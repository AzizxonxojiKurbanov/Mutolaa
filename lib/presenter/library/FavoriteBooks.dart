import 'package:flutter/foundation.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';

class FavoriteBooks {
  static final ValueNotifier<Set<String>> ids = ValueNotifier(<String>{});

  static bool contains(BookUI book) {
    return ids.value.contains(book.id);
  }

  static void toggle(BookUI book) {
    final next = Set<String>.from(ids.value);

    if (next.contains(book.id)) {
      next.remove(book.id);
    } else {
      next.add(book.id);
    }

    ids.value = next;
  }

  static List<BookUI> books() {
    return booksSource.where((book) => ids.value.contains(book.id)).toList();
  }
}

final List<BookUI> booksSource = books;
