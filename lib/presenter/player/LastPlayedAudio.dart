import 'package:flutter/foundation.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';

class LastPlayedAudioState {
  final BookUI book;
  final double position;

  const LastPlayedAudioState({required this.book, required this.position});

  LastPlayedAudioState copyWith({BookUI? book, double? position}) {
    return LastPlayedAudioState(
      book: book ?? this.book,
      position: position ?? this.position,
    );
  }
}

class LastPlayedAudio {
  static final ValueNotifier<LastPlayedAudioState?> current =
      ValueNotifier<LastPlayedAudioState?>(null);

  static void setBook(BookUI book) {
    final previous = current.value;

    if (previous?.book.id == book.id) {
      return;
    }

    current.value = LastPlayedAudioState(
      book: book,
      position: book.progress.clamp(0.0, 1.0).toDouble(),
    );
  }

  static void setPosition(double position) {
    final previous = current.value;
    if (previous == null) {
      return;
    }

    current.value = previous.copyWith(
      position: position.clamp(0.0, 1.0).toDouble(),
    );
  }
}
