import 'package:equatable/equatable.dart';
import '../../models/post_model.dart';
import '../../models/reel_model.dart';

/// State class for Feed management
class FeedState extends Equatable {
  final List<PostModel> posts;
  final List<ReelModel> reels;
  final bool isLoading;

  const FeedState({
    this.posts = const [],
    this.reels = const [],
    this.isLoading = false,
  });

  /// Create a copy of this state with some fields updated
  FeedState copyWith({
    List<PostModel>? posts,
    List<ReelModel>? reels,
    bool? isLoading,
  }) {
    return FeedState(
      posts: posts ?? this.posts,
      reels: reels ?? this.reels,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [posts, reels, isLoading];
}
