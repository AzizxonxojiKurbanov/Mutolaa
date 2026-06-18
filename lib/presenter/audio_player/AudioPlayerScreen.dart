import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mutolaa/presenter/home/widgets/CategoryUI.dart';
import 'package:mutolaa/presenter/player/LastPlayedAudio.dart';
import 'package:mutolaa/services/audio_book_handler.dart';
import 'package:mutolaa/utils/AppColors.dart';

class AudioPlayerScreen extends StatefulWidget {
  final BookUI book;

  const AudioPlayerScreen({super.key, required this.book});

  @override
  State<AudioPlayerScreen> createState() => _AudioPlayerScreenState();
}

class _AudioPlayerScreenState extends State<AudioPlayerScreen> {
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  late double _position;
  Duration _currentPosition = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _isLoadingAudio = true;
  String? _audioError;

  @override
  void initState() {
    super.initState();
    LastPlayedAudio.setBook(widget.book);
    _position = LastPlayedAudio.current.value?.book.id == widget.book.id
        ? LastPlayedAudio.current.value!.position
        : widget.book.progress.clamp(0.0, 1.0).toDouble();
    _bindPlayer();
    _loadAudio();
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerStateSub?.cancel();
    super.dispose();
  }

  void _bindPlayer() {
    _positionSub = audioBookHandler.positionStream.listen((position) {
      final duration = audioBookHandler.duration;
      if (!mounted || duration == null || duration.inMilliseconds <= 0) {
        return;
      }

      final progress = (position.inMilliseconds / duration.inMilliseconds)
          .clamp(0.0, 1.0)
          .toDouble();

      setState(() {
        _currentPosition = position;
        _duration = duration;
        _position = progress;
      });
      LastPlayedAudio.setPosition(progress);
    });

    _durationSub = audioBookHandler.durationStream.listen((duration) {
      if (!mounted || duration == null) {
        return;
      }

      setState(() {
        _duration = duration;
      });
    });

    _playerStateSub = audioBookHandler.playerStateStream.listen((state) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isPlaying = state.playing;
      });
    });
  }

  Future<void> _loadAudio() async {
    if (widget.book.audioUrl.isEmpty) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingAudio = false;
        _audioError = 'Audio fayl topilmadi.';
      });
      return;
    }

    try {
      final duration = await audioBookHandler.loadBook(
        widget.book,
        initialProgress: _position,
      );
      if (!mounted) {
        return;
      }

      if (duration != null) {
        _duration = duration;
        _currentPosition = Duration(
          milliseconds: (duration.inMilliseconds * _position).round(),
        );
      }

      setState(() {
        _isLoadingAudio = false;
        _audioError = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoadingAudio = false;
        _audioError = 'Audio faylni yuklab bo\'lmadi.';
        _isPlaying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final coverSize = math.min(MediaQuery.sizeOf(context).width * 0.56, 238.0);
    final currentChapter = _currentChapter(book);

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
              gradient: RadialGradient(
                center: Alignment(0, -0.4),
                radius: 0.86,
                colors: [
                  Color(0xFF4A2E13),
                  Color(0xFF17151A),
                  MyCol.background,
                ],
                stops: [0, 0.42, 1],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth > 420
                    ? 28.0
                    : 26.0;

                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        18,
                        horizontalPadding,
                        34,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _PlayerHeader(),
                          const SizedBox(height: 22),
                          const Text(
                            'NOW PLAYING',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF8C8D97),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 2.2,
                            ),
                          ),
                          const SizedBox(height: 38),
                          Center(
                            child: _DiscCover(
                              imageUrl: book.imageUrl,
                              size: coverSize,
                            ),
                          ),
                          SizedBox(height: constraints.maxHeight * 0.08),
                          _TrackInfo(book: book, chapterTitle: currentChapter),
                          const SizedBox(height: 34),
                          _SeekBar(
                            value: _position,
                            elapsedText: _elapsedText(book),
                            remainingText: _remainingText(book),
                            onChanged: (value) {
                              _seekToProgress(value);
                            },
                          ),
                          if (_isLoadingAudio || _audioError != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _isLoadingAudio
                                  ? 'Audio yuklanmoqda...'
                                  : _audioError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF9A9BA6),
                                fontSize: 13,
                              ),
                            ),
                          ],
                          const SizedBox(height: 30),
                          _PlaybackControls(
                            isPlaying: _isPlaying,
                            isLoading: _isLoadingAudio,
                            onPlayPause: _togglePlay,
                            onSeekBackward: () => _seekBySeconds(-15),
                            onSeekForward: () => _seekBySeconds(15),
                          ),
                        ],
                      ),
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

  String _currentChapter(BookUI book) {
    if (book.chapters.isEmpty) {
      return book.author;
    }

    final index = (book.currentChapter - 1).clamp(0, book.chapters.length - 1);
    return book.chapters[index].title;
  }

  String _elapsedText(BookUI book) {
    if (_duration.inMilliseconds <= 0) {
      return 'Chapter ${book.currentChapter} of ${book.totalChapters}';
    }

    return _formatDuration(_currentPosition);
  }

  String _remainingText(BookUI book) {
    if (_duration.inMilliseconds <= 0) {
      return book.remainingTime.replaceFirst('~', '');
    }

    final remaining = _duration - _currentPosition;
    final remainingMs = math.max<int>(0, remaining.inMilliseconds);

    return '-${_formatDuration(Duration(milliseconds: remainingMs))}';
  }

  Future<void> _togglePlay() async {
    if (_audioError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_audioError!)));
      return;
    }

    if (_isLoadingAudio) {
      return;
    }

    if (audioBookHandler.playing) {
      await audioBookHandler.pause();
    } else {
      await audioBookHandler.play();
    }
  }

  Future<void> _seekBySeconds(int seconds) async {
    final target = _currentPosition + Duration(seconds: seconds);
    final maxMs = _duration.inMilliseconds;
    final targetMs = target.inMilliseconds.clamp(0, maxMs).toInt();
    await audioBookHandler.seek(Duration(milliseconds: targetMs));
  }

  Future<void> _seekToProgress(
    double value, {
    bool updateLastPlayed = true,
  }) async {
    final progress = value.clamp(0.0, 1.0).toDouble();
    final duration = audioBookHandler.duration ?? _duration;

    setState(() {
      _position = progress;
    });

    if (updateLastPlayed) {
      LastPlayedAudio.setPosition(progress);
    }

    if (duration.inMilliseconds <= 0) {
      return;
    }

    final targetMs = (duration.inMilliseconds * progress).round();
    await audioBookHandler.seek(Duration(milliseconds: targetMs));
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }

    return '$minutes:$seconds';
  }
}

class _PlayerHeader extends StatelessWidget {
  const _PlayerHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _RoundButton(
          icon: Icons.keyboard_arrow_down_rounded,
          onTap: () => Navigator.of(context).pop(),
        ),
        _RoundButton(icon: Icons.more_horiz_rounded, onTap: () {}),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF27272D).withValues(alpha: 0.86),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: Colors.white, size: 24),
        ),
      ),
    );
  }
}

class _DiscCover extends StatelessWidget {
  final String imageUrl;
  final double size;

  const _DiscCover({required this.imageUrl, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF202125),
        boxShadow: [
          BoxShadow(
            color: MyCol.primary.withValues(alpha: 0.18),
            blurRadius: 46,
            spreadRadius: 6,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFF15161C),
                  child: const Icon(
                    Icons.menu_book_outlined,
                    color: Colors.white54,
                    size: 52,
                  ),
                );
              },
            ),
          ),
          Container(
            width: size * 0.14,
            height: size * 0.14,
            decoration: BoxDecoration(
              color: MyCol.primary,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF17181D), width: 3),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackInfo extends StatelessWidget {
  final BookUI book;
  final String chapterTitle;

  const _TrackInfo({required this.book, required this.chapterTitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  height: 1.08,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                chapterTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF9A9BA6), fontSize: 15),
              ),
              const SizedBox(height: 6),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF696A76), fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.bookmark_border_rounded),
          color: const Color(0xFFB9BAC3),
        ),
      ],
    );
  }
}

class _SeekBar extends StatelessWidget {
  final double value;
  final String elapsedText;
  final String remainingText;
  final ValueChanged<double> onChanged;

  const _SeekBar({
    required this.value,
    required this.elapsedText,
    required this.remainingText,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: MyCol.primary,
            inactiveTrackColor: const Color(0xFF2D2E36),
            thumbColor: Colors.white,
            overlayColor: MyCol.primary.withValues(alpha: 0.12),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
          ),
          child: Slider(value: value, min: 0, max: 1, onChanged: onChanged),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                elapsedText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF747580), fontSize: 12),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              remainingText,
              style: const TextStyle(color: Color(0xFF747580), fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }
}

class _PlaybackControls extends StatelessWidget {
  final bool isPlaying;
  final bool isLoading;
  final VoidCallback onPlayPause;
  final VoidCallback onSeekBackward;
  final VoidCallback onSeekForward;

  const _PlaybackControls({
    required this.isPlaying,
    required this.isLoading,
    required this.onPlayPause,
    required this.onSeekBackward,
    required this.onSeekForward,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ControlButton(icon: Icons.shuffle_rounded, onTap: () {}),
        _SkipButton(
          icon: Icons.skip_previous_rounded,
          seconds: 15,
          onTap: onSeekBackward,
        ),
        Material(
          color: isLoading ? const Color(0xFF6D6E78) : MyCol.primary,
          shape: const CircleBorder(),
          elevation: 10,
          shadowColor: MyCol.primary.withValues(alpha: 0.35),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPlayPause,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Icon(
                isLoading
                    ? Icons.hourglass_empty_rounded
                    : isPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                color: Colors.black,
                size: 42,
              ),
            ),
          ),
        ),
        _SkipButton(
          icon: Icons.skip_next_rounded,
          seconds: 15,
          onTap: onSeekForward,
        ),
        _ControlButton(icon: Icons.repeat_rounded, onTap: () {}),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ControlButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon),
      color: const Color(0xFF83848F),
      iconSize: 26,
    );
  }
}

class _SkipButton extends StatelessWidget {
  final IconData icon;
  final int seconds;
  final VoidCallback onTap;

  const _SkipButton({
    required this.icon,
    required this.seconds,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 38),
            Positioned(
              bottom: 2,
              child: Text(
                seconds.toString(),
                style: const TextStyle(color: Color(0xFF8E8F99), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
