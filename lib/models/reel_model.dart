import '../models/user_model.dart';

class ReelModel {
  final String id;
  final String userId;
  final UserModel? user; // Populated when fetching with user join
  final String caption;
  final String videoUrl; // Cloudflare R2 URL
  final String? thumbnailUrl; // Cloudflare R2 thumbnail URL
  final int duration; // in seconds
  final int likesCount;
  final int commentsCount;
  final int viewsCount;
  final int sharesCount;
  final DateTime createdAt;
  final bool isLiked;
  final List<String>? tags;

  ReelModel({
    required this.id,
    required this.userId,
    this.user,
    required this.caption,
    required this.videoUrl,
    this.thumbnailUrl,
    this.duration = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.viewsCount = 0,
    this.sharesCount = 0,
    required this.createdAt,
    this.isLiked = false,
    this.tags,
  });

  // Convert to JSON for Supabase
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'caption': caption,
      'video_url': videoUrl,
      'thumbnail_url': thumbnailUrl,
      'duration': duration,
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'views_count': viewsCount,
      'shares_count': sharesCount,
      'created_at': createdAt.toIso8601String(),
      'tags': tags,
    };
  }

  // Create from Supabase JSON
  factory ReelModel.fromJson(Map<String, dynamic> json) {
    return ReelModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      caption: json['caption'] as String? ?? '',
      videoUrl: json['video_url'] as String,
      thumbnailUrl: json['thumbnail_url'] as String?,
      duration: json['duration'] as int? ?? 0,
      likesCount: json['likes_count'] as int? ?? 0,
      commentsCount: json['comments_count'] as int? ?? 0,
      viewsCount: json['views_count'] as int? ?? 0,
      sharesCount: json['shares_count'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      isLiked: json['is_liked'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>(),
    );
  }

  // Copy with for immutability
  ReelModel copyWith({
    String? id,
    String? userId,
    UserModel? user,
    String? caption,
    String? videoUrl,
    String? thumbnailUrl,
    int? duration,
    int? likesCount,
    int? commentsCount,
    int? viewsCount,
    int? sharesCount,
    DateTime? createdAt,
    bool? isLiked,
    List<String>? tags,
  }) {
    return ReelModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      caption: caption ?? this.caption,
      videoUrl: videoUrl ?? this.videoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      duration: duration ?? this.duration,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      viewsCount: viewsCount ?? this.viewsCount,
      sharesCount: sharesCount ?? this.sharesCount,
      createdAt: createdAt ?? this.createdAt,
      isLiked: isLiked ?? this.isLiked,
      tags: tags ?? this.tags,
    );
  }

  // Helper getters for UI compatibility
  String? get authorImage => user?.profileImage;
  String get authorName => user?.name ?? 'Unknown User';
  String get authorRole => user?.roleDisplayName ?? 'Player';

  // Formatted views helper
  String get formattedViews {
    if (viewsCount >= 1000000) {
      return '${(viewsCount / 1000000).toStringAsFixed(1)}M';
    } else if (viewsCount >= 1000) {
      return '${(viewsCount / 1000).toStringAsFixed(1)}K';
    }
    return viewsCount.toString();
  }

  // Formatted likes helper
  String get formattedLikes {
    if (likesCount >= 1000000) {
      return '${(likesCount / 1000000).toStringAsFixed(1)}M';
    } else if (likesCount >= 1000) {
      return '${(likesCount / 1000).toStringAsFixed(1)}K';
    }
    return likesCount.toString();
  }
}
