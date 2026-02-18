import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/post_model.dart';
import '../../models/reel_model.dart';

import '../../utils/dummy_data.dart';
import 'feed_state.dart';

class FeedCubit extends Cubit<FeedState> {
  FeedCubit() : super(const FeedState()) {
    loadFeed();
  }

  /// Load feed data with football-related posts
  Future<void> loadFeed() async {
    emit(state.copyWith(isLoading: true));

    await Future.delayed(const Duration(milliseconds: 500));

    // Football/sports-related posts
    final List<PostModel> footballPosts = [
      PostModel(
        id: '1',
        authorId: 'scout_ai_official',
        authorName: 'ScoutAI Official',
        authorRole: 'Scout',
        content:
            '🔥 أفضل 10 مواهب شابة في كرة القدم لعام 2024!\n\nشاهد التحليل الكامل للاعبين الواعدين اللي هيغيروا عالم الكرة في السنين الجاية. من تتوقع يكون النجم القادم؟\n\n#ScoutAI #كرة_القدم #مواهب_شابة',
        mediaType: PostMediaType.image,
        mediaUrls: [
          'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=800&h=600&fit=crop'
        ],
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        likes: 234,
        comments: 45,
        shares: 67,
      ),
      PostModel(
        id: '2',
        authorId: 'coach_ahmed',
        authorName: 'Ahmed Hassan',
        authorRole: 'Coach',
        content:
            '⚽ نصائح تدريبية للناشئين:\n\n1️⃣ التركيز على الأساسيات\n2️⃣ تطوير المهارات الفردية\n3️⃣ فهم خطط اللعب\n4️⃣ الانضباط والالتزام\n\nالموهبة وحدها مش كافية، الشغل الجاد هو الفارق! 💪\n\n#تدريب #كرة_قدم',
        mediaType: PostMediaType.image,
        mediaUrls: [
          'https://images.unsplash.com/photo-1526232761682-d26e03ac148e?w=800&h=600&fit=crop'
        ],
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        likes: 189,
        comments: 32,
        shares: 41,
      ),
      PostModel(
        id: '3',
        authorId: 'player_mohamed',
        authorName: 'Mohamed Salah Fan',
        authorRole: 'Player',
        content:
            '🏆 محمد صلاح يواصل تحطيم الأرقام القياسية!\n\nالفرعون المصري سجل هدفه رقم 200 مع ليفربول، إنجاز تاريخي لأسطورة عربية 🇪🇬\n\nفخورين بيك يا مو! ❤️\n\n#محمد_صلاح #ليفربول #كرة_القدم',
        mediaType: PostMediaType.image,
        mediaUrls: [
          'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&h=600&fit=crop'
        ],
        timestamp: DateTime.now().subtract(const Duration(hours: 8)),
        likes: 567,
        comments: 89,
        shares: 123,
        isLiked: true,
      ),
      PostModel(
        id: '4',
        authorId: 'tactical_analysis',
        authorName: 'Tactical Insights',
        authorRole: 'Scout',
        content:
            '📊 تحليل تكتيكي: خطة 4-3-3 vs 3-5-2\n\nكيف تستغل نقاط الضعف في خطة الخصم؟\n\n✅ السيطرة على الوسط\n✅ استغلال الأطراف\n✅ الضغط العالي\n\nالتفاصيل الكاملة قريباً!\n\n#تحليل_تكتيكي #كرة_القدم',
        mediaType: PostMediaType.image,
        mediaUrls: [
          'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&h=600&fit=crop'
        ],
        timestamp: DateTime.now().subtract(const Duration(hours: 12)),
        likes: 145,
        comments: 28,
        shares: 52,
      ),
      PostModel(
        id: '5',
        authorId: 'scout_pro',
        authorName: 'Pro Scout Egypt',
        authorRole: 'Scout',
        content:
            '🔍 كشافة الأهلي تراقب لاعب واعد!\n\nمصادر تؤكد اهتمام النادي الأهلي بضم لاعب الوسط الشاب من دوري الناشئين. اللاعب عمره 17 سنة ويمتلك مهارات استثنائية.\n\nهل ده النجم القادم للقلعة الحمراء؟ 🔴\n\n#الأهلي #انتقالات #كشافة',
        mediaType: PostMediaType.image,
        mediaUrls: [
          'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&h=600&fit=crop'
        ],
        timestamp: DateTime.now().subtract(const Duration(hours: 15)),
        likes: 312,
        comments: 67,
        shares: 89,
      ),
    ];

    emit(state.copyWith(
      posts: footballPosts,
      reels: List<ReelModel>.from(DummyData.reels),
      isLoading: false,
    ));
  }

  /// Refresh feed
  Future<void> refreshFeed() async {
    await loadFeed();
  }

  /// Toggle like on post
  void toggleLikePost(String postId) {
    final posts = List<PostModel>.from(state.posts);
    final index = posts.indexWhere((p) => p.id == postId);

    if (index != -1) {
      final post = posts[index];
      posts[index] = post.copyWith(
        isLiked: !post.isLiked,
        likes: post.isLiked ? post.likes - 1 : post.likes + 1,
      );

      emit(state.copyWith(posts: posts));
    }
  }

  /// Toggle bookmark on post
  void toggleBookmarkPost(String postId) {
    final posts = List<PostModel>.from(state.posts);
    final index = posts.indexWhere((p) => p.id == postId);

    if (index != -1) {
      final post = posts[index];
      posts[index] = post.copyWith(
        isBookmarked: !post.isBookmarked,
        bookmarks: post.isBookmarked ? post.bookmarks - 1 : post.bookmarks + 1,
      );

      emit(state.copyWith(posts: posts));
    }
  }

  /// Share a post
  void sharePost(String postId) {
    final posts = List<PostModel>.from(state.posts);
    final index = posts.indexWhere((p) => p.id == postId);

    if (index != -1) {
      final post = posts[index];
      posts[index] = post.copyWith(
        shares: post.shares + 1,
      );

      emit(state.copyWith(posts: posts));
    }
  }

  /// Toggle like on reel
  void toggleLikeReel(String reelId) {
    final reels = List<ReelModel>.from(state.reels);
    final index = reels.indexWhere((r) => r.id == reelId);

    if (index != -1) {
      final reel = reels[index];
      reels[index] = reel.copyWith(
        isLiked: !reel.isLiked,
        likesCount: reel.isLiked ? reel.likesCount - 1 : reel.likesCount + 1,
      );

      emit(state.copyWith(reels: reels));
    }
  }

  /// Increment views on a reel
  void incrementReelViews(String reelId) {
    final reels = List<ReelModel>.from(state.reels);
    final index = reels.indexWhere((r) => r.id == reelId);

    if (index != -1) {
      final reel = reels[index];
      reels[index] = reel.copyWith(
        viewsCount: reel.viewsCount + 1,
      );

      emit(state.copyWith(reels: reels));
    }
  }

  /// Toggle bookmark on reel
  void toggleBookmarkReel(String reelId) {
    final reels = List<ReelModel>.from(state.reels);
    final index = reels.indexWhere((r) => r.id == reelId);

    if (index != -1) {
      // ReelModel doesn't have isBookmarked field, so just emit state
      emit(state.copyWith(reels: reels));
    }
  }
}
