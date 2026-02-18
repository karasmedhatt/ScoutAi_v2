import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../models/post_model.dart';
import '../cubits/feed/feed_cubit.dart';
import '../theme/app_colors.dart';
import '../widgets/user_avatar.dart';
import '../models/user_model.dart';
import '../features/auth/domain/entities/user.dart';

class PostCard extends StatelessWidget {
  final PostModel post;

  const PostCard({super.key, required this.post});

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(timestamp);
    }
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  UserRole _getRoleFromString(String roleString) {
    switch (roleString.toLowerCase()) {
      case 'coach':
        return UserRole.coach;
      case 'scout':
        return UserRole.scout;
      default:
        return UserRole.player;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Info
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                UserAvatar(
                  imageUrl: post.authorImage,
                  name: post.authorName,
                  role: _getRoleFromString(post.authorRole),
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      Text(
                        '${post.authorRole} • ${_formatTimestamp(post.timestamp)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () {
                    // TODO: Show post options
                  },
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              post.content,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),

          // Media
          if (post.mediaUrls != null && post.mediaUrls!.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (post.mediaType == PostMediaType.image ||
                post.mediaType == PostMediaType.video)
              Image.network(
                post.mediaUrls!.first,
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 300,
                    color: AppColors.surfaceDark,
                    child: const Center(
                      child: Icon(Icons.broken_image,
                          size: 48, color: AppColors.textGrey),
                    ),
                  );
                },
              ),
            if (post.mediaType == PostMediaType.multiImage)
              SizedBox(
                height: 300,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: post.mediaUrls!.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        left: index == 0 ? 12 : 4,
                        right: index == post.mediaUrls!.length - 1 ? 12 : 4,
                      ),
                      child: Image.network(
                        post.mediaUrls![index],
                        height: 300,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 200,
                            color: AppColors.surfaceDark,
                            child: const Center(
                              child: Icon(Icons.broken_image,
                                  color: AppColors.textGrey),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
          ],

          // Interaction Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_formatCount(post.likes)} likes',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
                Text(
                  '${_formatCount(post.comments)} comments',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  '${_formatCount(post.shares)} shares',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Interaction Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                onPressed: () {
                  context.read<FeedCubit>().toggleLikePost(post.id);
                },
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_outline,
                  color: post.isLiked ? AppColors.error : AppColors.textGrey,
                ),
              ),
              IconButton(
                onPressed: () {
                  // TODO: Open comments
                },
                icon: const Icon(Icons.comment_outlined,
                    color: AppColors.textGrey),
              ),
              IconButton(
                onPressed: () {
                  context.read<FeedCubit>().sharePost(post.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Post shared!')),
                  );
                },
                icon:
                    const Icon(Icons.share_outlined, color: AppColors.textGrey),
              ),
              IconButton(
                onPressed: () {
                  context.read<FeedCubit>().toggleBookmarkPost(post.id);
                },
                icon: Icon(
                  post.isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                  color: post.isBookmarked
                      ? AppColors.scoutAILime
                      : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
