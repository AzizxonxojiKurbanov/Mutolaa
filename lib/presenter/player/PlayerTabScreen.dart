import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mutolaa/presenter/audio_player/AudioPlayerScreen.dart';
import 'package:mutolaa/presenter/player/LastPlayedAudio.dart';
import 'package:mutolaa/utils/AppColors.dart';

class PlayerTabScreen extends StatelessWidget {
  const PlayerTabScreen({super.key});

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
                'Now Playing',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ValueListenableBuilder<LastPlayedAudioState?>(
                  valueListenable: LastPlayedAudio.current,
                  builder: (context, lastPlayed, child) {
                    if (lastPlayed == null) {
                      return const _EmptyPlayerState();
                    }

                    return _LastPlayedCard(lastPlayed: lastPlayed);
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

class _LastPlayedCard extends StatelessWidget {
  final LastPlayedAudioState lastPlayed;

  const _LastPlayedCard({required this.lastPlayed});

  @override
  Widget build(BuildContext context) {
    final book = lastPlayed.book;
    final progressPercent = (lastPlayed.position * 100).round();

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF121319),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF252631)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                book.imageUrl,
                width: 170,
                height: 230,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 170,
                    height: 230,
                    color: const Color(0xFF1B1C23),
                    child: const Icon(
                      Icons.menu_book_outlined,
                      color: Colors.white54,
                      size: 48,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),
            Text(
              book.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF8F909B), fontSize: 15),
            ),
            const SizedBox(height: 18),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: lastPlayed.position,
                minHeight: 7,
                backgroundColor: const Color(0xFF2A2B31),
                valueColor: const AlwaysStoppedAnimation<Color>(MyCol.primary),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '$progressPercent%',
                style: const TextStyle(
                  color: MyCol.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => AudioPlayerScreen(book: book),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Continue Listening'),
              style: FilledButton.styleFrom(
                backgroundColor: MyCol.primary,
                foregroundColor: Colors.black,
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPlayerState extends StatelessWidget {
  const _EmptyPlayerState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF121319),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF252631)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                color: MyCol.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: MyCol.primary,
                size: 52,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No audio selected yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap Listen Now on any book and it will stay here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF8F909B),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
