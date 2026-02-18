enum PostMediaType { text, image, video, multiImage }

enum PostVisibility { connections, everyone }

class PostModel {
  final String id;
  final String authorId;
  final String authorName;
  final String? authorImage;
  final String authorRole; // Player, Coach, Scout
  final String content;
  final List<String>? mediaUrls;
  final PostMediaType mediaType;
  final PostVisibility visibility;
  final DateTime timestamp;
  final int likes;
  final int comments;
  final int shares;
  final int bookmarks;
  final bool isLiked;
  final bool isBookmarked;

  PostModel({
    required this.id,
    required this.authorId,
    required this.authorName,
    this.authorImage,
    required this.authorRole,
    required this.content,
    this.mediaUrls,
    this.mediaType = PostMediaType.text,
    this.visibility = PostVisibility.everyone,
    required this.timestamp,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.bookmarks = 0,
    this.isLiked = false,
    this.isBookmarked = false,
  });

  PostModel copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorImage,
    String? authorRole,
    String? content,
    List<String>? mediaUrls,
    PostMediaType? mediaType,
    PostVisibility? visibility,
    DateTime? timestamp,
    int? likes,
    int? comments,
    int? shares,
    int? bookmarks,
    bool? isLiked,
    bool? isBookmarked,
  }) {
    return PostModel(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorImage: authorImage ?? this.authorImage,
      authorRole: authorRole ?? this.authorRole,
      content: content ?? this.content,
      mediaUrls: mediaUrls ?? this.mediaUrls,
      mediaType: mediaType ?? this.mediaType,
      visibility: visibility ?? this.visibility,
      timestamp: timestamp ?? this.timestamp,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      shares: shares ?? this.shares,
      bookmarks: bookmarks ?? this.bookmarks,
      isLiked: isLiked ?? this.isLiked,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}
