class CategoryUI {
  final String title;

  CategoryUI({required this.title});
}

final List<CategoryUI> categories = [
  CategoryUI(title: 'Fiction'),
  CategoryUI(title: 'Science'),
  CategoryUI(title: 'History'),
  CategoryUI(title: 'Religion'),
  CategoryUI(title: 'Business'),
  CategoryUI(title: 'Psychology'),
];

class BookChapterUI {
  final String title;
  final String duration;
  final bool isCompleted;
  final String audioUrl;
  final String audioPath;

  const BookChapterUI({
    required this.title,
    required this.duration,
    this.isCompleted = false,
    this.audioUrl = '',
    this.audioPath = '',
  });

  factory BookChapterUI.fromJson(Map<String, dynamic> json) {
    return BookChapterUI(
      title: json['title']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      isCompleted: json['isCompleted'] == true,
      audioUrl: (json['audioUrl'] ?? json['audio_url'])?.toString() ?? '',
      audioPath: (json['audioPath'] ?? json['audio_path'])?.toString() ?? '',
    );
  }
}

class BookUI {
  final String id;
  final String title;
  final String author;
  final String narrator;
  final String imageUrl;
  final List<String> genres;
  final double rating;
  final int reviewCount;
  final String duration;
  final int pages;
  final double progress;
  final int currentChapter;
  final int totalChapters;
  final String remainingTime;
  final String description;
  final List<BookChapterUI> chapters;
  final String pdfUrl;
  final String audioUrl;

  const BookUI({
    required this.id,
    required this.title,
    required this.author,
    required this.narrator,
    required this.imageUrl,
    required this.genres,
    required this.rating,
    required this.reviewCount,
    required this.duration,
    required this.pages,
    required this.progress,
    required this.currentChapter,
    required this.totalChapters,
    required this.remainingTime,
    required this.description,
    required this.chapters,
    this.pdfUrl = '',
    this.audioUrl = '',
  });

  String get heroTag => 'book-cover-$id';

  String get formattedReviewCount {
    if (reviewCount >= 1000) {
      return '${(reviewCount / 1000).toStringAsFixed(1)}K';
    }

    return reviewCount.toString();
  }

  factory BookUI.fromJson(Map<String, dynamic> json) {
    final title = json['title']?.toString() ?? '';
    final id = json['id']?.toString() ?? '';
    final chapters = _chapterList(json['chapters']);
    final currentChapter = _intValue(
      json['currentChapter'] ?? json['current_chapter'],
    );
    final totalChapters = _intValue(
      json['totalChapters'] ?? json['total_chapters'],
    );

    return BookUI(
      id: id.isNotEmpty ? id : _slug(title),
      title: title,
      author: json['author']?.toString() ?? '',
      narrator: json['narrator']?.toString() ?? '',
      imageUrl:
          (json['imageUrl'] ?? json['image_url'] ?? json['cover_url'])
              ?.toString() ??
          '',
      genres: _stringList(json['genres']),
      rating: _doubleValue(json['rating']),
      reviewCount: _intValue(json['reviewCount'] ?? json['review_count']),
      duration: json['duration']?.toString() ?? '',
      pages: _intValue(json['pages']),
      progress: _doubleValue(json['progress']).clamp(0, 1).toDouble(),
      currentChapter: currentChapter > 0 ? currentChapter : 1,
      totalChapters: totalChapters > 0
          ? totalChapters
          : chapters.isNotEmpty
          ? chapters.length
          : 1,
      remainingTime:
          (json['remainingTime'] ?? json['remaining_time'])?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      chapters: chapters,
      pdfUrl: (json['pdfUrl'] ?? json['pdf_url'])?.toString() ?? '',
      audioUrl: (json['audioUrl'] ?? json['audio_url'])?.toString() ?? '',
    );
  }

  BookUI copyWith({
    String? id,
    String? title,
    String? author,
    String? narrator,
    String? imageUrl,
    List<String>? genres,
    double? rating,
    int? reviewCount,
    String? duration,
    int? pages,
    double? progress,
    int? currentChapter,
    int? totalChapters,
    String? remainingTime,
    String? description,
    List<BookChapterUI>? chapters,
    String? pdfUrl,
    String? audioUrl,
  }) {
    return BookUI(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      narrator: narrator ?? this.narrator,
      imageUrl: imageUrl ?? this.imageUrl,
      genres: genres ?? this.genres,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      duration: duration ?? this.duration,
      pages: pages ?? this.pages,
      progress: progress ?? this.progress,
      currentChapter: currentChapter ?? this.currentChapter,
      totalChapters: totalChapters ?? this.totalChapters,
      remainingTime: remainingTime ?? this.remainingTime,
      description: description ?? this.description,
      chapters: chapters ?? this.chapters,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      audioUrl: audioUrl ?? this.audioUrl,
    );
  }
}

final List<BookUI> books = [
  BookUI(
    id: 'atomic-habits',
    title: "Atomic Habits",
    author: "James Clear",
    narrator: "James Clear",
    imageUrl: "https://picsum.photos/id/24/300/450",
    genres: const ['Psychology', 'Business'],
    rating: 4.8,
    reviewCount: 18420,
    duration: '5h 35m',
    pages: 320,
    progress: 0.65,
    currentChapter: 3,
    totalChapters: 6,
    remainingTime: '~2h 10m remaining',
    description:
        'Tiny changes can produce remarkable results. This practical guide shows how habits are formed, how to build better systems, and how small daily improvements compound into meaningful change.',
    chapters: const [
      BookChapterUI(
        title: 'The Surprising Power of Atomic Habits',
        duration: '42m',
        isCompleted: true,
      ),
      BookChapterUI(
        title: 'How Your Habits Shape Your Identity',
        duration: '38m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'The Four Laws of Behavior Change', duration: '51m'),
      BookChapterUI(title: 'Make It Obvious', duration: '47m'),
    ],
  ),
  BookUI(
    id: 'deep-work',
    title: "Deep Work",
    author: "Cal Newport",
    narrator: "Jeff Bottoms",
    imageUrl: "https://picsum.photos/id/25/300/450",
    genres: const ['Business', 'Psychology'],
    rating: 4.7,
    reviewCount: 12880,
    duration: '7h 44m',
    pages: 304,
    progress: 0.42,
    currentChapter: 2,
    totalChapters: 7,
    remainingTime: '~4h 28m remaining',
    description:
        'A focused look at why distraction-free concentration matters and how to train your attention for work that is valuable, rare, and difficult to replicate.',
    chapters: const [
      BookChapterUI(
        title: 'Deep Work Is Valuable',
        duration: '48m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'Deep Work Is Rare', duration: '44m'),
      BookChapterUI(title: 'Deep Work Is Meaningful', duration: '53m'),
      BookChapterUI(title: 'Work Deeply', duration: '1h 06m'),
    ],
  ),
  BookUI(
    id: 'psychology-of-money',
    title: "The Psychology of Money",
    author: "Morgan Housel",
    narrator: "Chris Hill",
    imageUrl: "https://picsum.photos/id/26/300/450",
    genres: const ['Business', 'Psychology'],
    rating: 4.9,
    reviewCount: 25640,
    duration: '5h 48m',
    pages: 256,
    progress: 0.3,
    currentChapter: 4,
    totalChapters: 12,
    remainingTime: '~4h 03m remaining',
    description:
        'Money decisions are shaped by behavior, luck, risk, and personal history. These short lessons explore how people think about wealth and why doing well with money is not only about math.',
    chapters: const [
      BookChapterUI(
        title: 'No One Is Crazy',
        duration: '28m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'Luck and Risk', duration: '31m', isCompleted: true),
      BookChapterUI(title: 'Never Enough', duration: '25m'),
      BookChapterUI(title: 'Confounding Compounding', duration: '30m'),
    ],
  ),
  BookUI(
    id: 'rich-dad-poor-dad',
    title: "Rich Dad Poor Dad",
    author: "Robert T. Kiyosaki",
    narrator: "Tim Wheeler",
    imageUrl: "https://picsum.photos/id/27/300/450",
    genres: const ['Business'],
    rating: 4.6,
    reviewCount: 33490,
    duration: '6h 09m',
    pages: 336,
    progress: 0.18,
    currentChapter: 1,
    totalChapters: 8,
    remainingTime: '~5h 02m remaining',
    description:
        'A personal finance classic about assets, liabilities, and the mindset shift between working for money and making money work for you.',
    chapters: const [
      BookChapterUI(title: 'Rich Dad, Poor Dad', duration: '41m'),
      BookChapterUI(title: 'The Rich Do Not Work for Money', duration: '46m'),
      BookChapterUI(title: 'Why Teach Financial Literacy?', duration: '49m'),
    ],
  ),
  BookUI(
    id: 'think-and-grow-rich',
    title: "Think and Grow Rich",
    author: "Napoleon Hill",
    narrator: "Erik Synnestvedt",
    imageUrl: "https://picsum.photos/id/28/300/450",
    genres: const ['Business', 'History'],
    rating: 4.5,
    reviewCount: 19930,
    duration: '9h 35m',
    pages: 238,
    progress: 0.72,
    currentChapter: 10,
    totalChapters: 13,
    remainingTime: '~2h 41m remaining',
    description:
        'A landmark success book built around desire, persistence, organized planning, and the mental habits Hill believed shaped achievement.',
    chapters: const [
      BookChapterUI(title: 'Desire', duration: '39m', isCompleted: true),
      BookChapterUI(title: 'Faith', duration: '43m', isCompleted: true),
      BookChapterUI(
        title: 'Autosuggestion',
        duration: '35m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'Persistence', duration: '46m'),
    ],
  ),
  BookUI(
    id: 'the-power-of-now',
    title: "The Power of Now",
    author: "Eckhart Tolle",
    narrator: "Eckhart Tolle",
    imageUrl: "https://picsum.photos/id/29/300/450",
    genres: const ['Religion', 'Psychology'],
    rating: 4.7,
    reviewCount: 22780,
    duration: '7h 37m',
    pages: 236,
    progress: 0.51,
    currentChapter: 5,
    totalChapters: 10,
    remainingTime: '~3h 44m remaining',
    description:
        'A reflective guide to presence, awareness, and stepping away from repetitive thought patterns in order to live more fully in the current moment.',
    chapters: const [
      BookChapterUI(
        title: 'You Are Not Your Mind',
        duration: '45m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'Consciousness', duration: '52m', isCompleted: true),
      BookChapterUI(title: 'Moving Deeply Into the Now', duration: '48m'),
      BookChapterUI(title: 'Mind Strategies', duration: '43m'),
    ],
  ),
  BookUI(
    id: 'the-7-habits',
    title: "The 7 Habits",
    author: "Stephen R. Covey",
    narrator: "Stephen R. Covey",
    imageUrl: "https://picsum.photos/id/30/300/450",
    genres: const ['Business', 'Psychology'],
    rating: 4.8,
    reviewCount: 30110,
    duration: '13h 04m',
    pages: 381,
    progress: 0.27,
    currentChapter: 4,
    totalChapters: 14,
    remainingTime: '~9h 32m remaining',
    description:
        'A principle-centered framework for personal effectiveness, from proactivity and prioritization to collaboration and continuous renewal.',
    chapters: const [
      BookChapterUI(title: 'Inside-Out', duration: '55m', isCompleted: true),
      BookChapterUI(title: 'Be Proactive', duration: '1h 02m'),
      BookChapterUI(title: 'Begin With the End in Mind', duration: '58m'),
    ],
  ),
  BookUI(
    id: 'start-with-why',
    title: "Start With Why",
    author: "Simon Sinek",
    narrator: "Simon Sinek",
    imageUrl: "https://picsum.photos/id/31/300/450",
    genres: const ['Business'],
    rating: 4.6,
    reviewCount: 15320,
    duration: '7h 18m',
    pages: 256,
    progress: 0.08,
    currentChapter: 1,
    totalChapters: 6,
    remainingTime: '~6h 43m remaining',
    description:
        'An exploration of why purpose-driven leaders and organizations inspire stronger loyalty, clearer decisions, and more lasting movements.',
    chapters: const [
      BookChapterUI(
        title: 'A World That Does Not Start With Why',
        duration: '51m',
      ),
      BookChapterUI(title: 'The Golden Circle', duration: '1h 03m'),
      BookChapterUI(
        title: 'This Is Not Opinion, This Is Biology',
        duration: '49m',
      ),
    ],
  ),
  BookUI(
    id: 'cant-hurt-me',
    title: "Can't Hurt Me",
    author: "David Goggins",
    narrator: "David Goggins",
    imageUrl: "https://picsum.photos/id/32/300/450",
    genres: const ['Psychology'],
    rating: 4.9,
    reviewCount: 41050,
    duration: '13h 37m',
    pages: 364,
    progress: 0.86,
    currentChapter: 9,
    totalChapters: 11,
    remainingTime: '~1h 54m remaining',
    description:
        'A blunt memoir about endurance, discipline, and mental toughness, built around the hard lessons that shaped Goggins from childhood through elite military training.',
    chapters: const [
      BookChapterUI(
        title: 'I Should Have Been a Statistic',
        duration: '1h 08m',
        isCompleted: true,
      ),
      BookChapterUI(
        title: 'Truth Hurts',
        duration: '1h 14m',
        isCompleted: true,
      ),
      BookChapterUI(
        title: 'The Impossible Task',
        duration: '1h 09m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'Taking Souls', duration: '1h 02m'),
    ],
  ),
  BookUI(
    id: 'ikigai',
    title: "Ikigai",
    author: "Hector Garcia and Francesc Miralles",
    narrator: "Walter Dixon",
    imageUrl: "https://picsum.photos/id/33/300/450",
    genres: const ['Science', 'Psychology'],
    rating: 4.5,
    reviewCount: 17680,
    duration: '3h 23m',
    pages: 208,
    progress: 0.58,
    currentChapter: 5,
    totalChapters: 9,
    remainingTime: '~1h 25m remaining',
    description:
        'A compact guide to the Japanese idea of ikigai, connecting purpose, daily rhythms, community, movement, and longevity through simple practices.',
    chapters: const [
      BookChapterUI(title: 'Ikigai', duration: '22m', isCompleted: true),
      BookChapterUI(
        title: 'Antiaging Secrets',
        duration: '28m',
        isCompleted: true,
      ),
      BookChapterUI(title: 'From Logotherapy to Ikigai', duration: '26m'),
      BookChapterUI(title: 'Find Flow in Everything', duration: '31m'),
    ],
  ),
];

List<String> _stringList(Object? value) {
  if (value is List) {
    return value
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  if (value is String) {
    return value
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  return const [];
}

List<BookChapterUI> _chapterList(Object? value) {
  if (value is List) {
    return value
        .whereType<Map<String, dynamic>>()
        .map(BookChapterUI.fromJson)
        .toList();
  }

  return const [];
}

int _intValue(Object? value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _doubleValue(Object? value) {
  if (value is double) {
    return value;
  }

  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? 0;
}

String _slug(String value) {
  final slug = value
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  return slug.isEmpty ? 'book' : slug;
}
