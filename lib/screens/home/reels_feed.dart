import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import '../../models/reel_model.dart';
import '../../cubits/feed/feed_cubit.dart';
import '../../cubits/feed/feed_state.dart';
import '../../theme/app_colors.dart';
import '../../widgets/user_avatar.dart';
import '../../models/user_model.dart';
import '../../features/auth/domain/entities/user.dart';

class ReelsFeed extends StatefulWidget {
  const ReelsFeed({super.key});

  @override
  State<ReelsFeed> createState() => _ReelsFeedState();
}

class _ReelsFeedState extends State<ReelsFeed> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FeedCubit, FeedState>(
      builder: (context, state) {
        if (state.isLoading && state.reels.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.reels.isEmpty) {
          return const Center(
            child: Text('No reels available'),
          );
        }

        return PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: state.reels.length,
          onPageChanged: (index) {
            setState(() {
              _currentPage = index;
            });
            context.read<FeedCubit>().incrementReelViews(state.reels[index].id);
          },
          itemBuilder: (context, index) {
            return ReelItem(
              reel: state.reels[index],
              isActive: index == _currentPage,
            );
          },
        );
      },
    );
  }
}

class ReelItem extends StatefulWidget {
  final ReelModel reel;
  final bool isActive;

  const ReelItem({
    super.key,
    required this.reel,
    required this.isActive,
  });

  @override
  State<ReelItem> createState() => _ReelItemState();
}

class _ReelItemState extends State<ReelItem> {
  VideoPlayerController? _videoController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(ReelItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _videoController?.play();
    } else if (!widget.isActive && oldWidget.isActive) {
      _videoController?.pause();
    }
  }

  Future<void> _initializeVideo() async {
    try {
      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(widget.reel.videoUrl),
      );
      await _videoController!.initialize();
      _videoController!.setLooping(true);
      if (widget.isActive) {
        _videoController!.play();
      }
      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      // Handle video initialization error
      print('Error initializing video: $e');
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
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
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player
        GestureDetector(
          onTap: () {
            if (_videoController != null) {
              if (_videoController!.value.isPlaying) {
                _videoController!.pause();
              } else {
                _videoController!.play();
              }
            }
          },
          child: _isInitialized && _videoController != null
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoController!.value.size.width,
                    height: _videoController!.value.size.height,
                    child: VideoPlayer(_videoController!),
                  ),
                )
              : Container(
                  color: AppColors.pureBlack,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color.fromARGB(93, 185, 216, 46),
                    ),
                  ),
                ),
        ),

        // Gradient Overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child:
              // Simple black overlay
              Container(
            decoration: const BoxDecoration(
              color: Color(0x40000000), // Semi-transparent black
            ),
          ),
        ),

        // Right Side Interactions
        Positioned(
          right: 12,
          bottom: 100,
          child: Column(
            children: [
              // Like Button
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      context.read<FeedCubit>().toggleLikeReel(widget.reel.id);
                    },
                    icon: Icon(
                      widget.reel.isLiked
                          ? Icons.favorite
                          : Icons.favorite_outline,
                      color: widget.reel.isLiked
                          ? AppColors.error
                          : AppColors.textWhite,
                      size: 32,
                    ),
                  ),
                  Text(
                    widget.reel.formattedLikes,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Comment Button
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      // TODO: Open comments
                    },
                    icon: const Icon(
                      Icons.chat_bubble_outline,
                      color: AppColors.textWhite,
                      size: 32,
                    ),
                  ),
                  Text(
                    widget.reel.commentsCount > 1000
                        ? '${(widget.reel.commentsCount / 1000).toStringAsFixed(1)}K'
                        : widget.reel.commentsCount.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Share Button
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Reel shared!')),
                      );
                    },
                    icon: const Icon(
                      Icons.share_outlined,
                      color: AppColors.textWhite,
                      size: 32,
                    ),
                  ),
                  Text(
                    widget.reel.sharesCount > 1000
                        ? '${(widget.reel.sharesCount / 1000).toStringAsFixed(1)}K'
                        : widget.reel.sharesCount.toString(),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Views Count
              Column(
                children: [
                  const Icon(
                    Icons.visibility_outlined,
                    color: AppColors.textWhite,
                    size: 28,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.reel.formattedViews,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Bottom Author Info
        Positioned(
          left: 12,
          bottom: 20,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author
              Row(
                children: [
                  UserAvatar(
                    imageUrl: widget.reel.authorImage,
                    name: widget.reel.authorName,
                    role: _getRoleFromString(widget.reel.authorRole),
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.reel.authorName,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textWhite,
                                  ),
                        ),
                        Text(
                          widget.reel.authorRole,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textGrey,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Caption
              if (widget.reel.caption.isNotEmpty)
                Text(
                  widget.reel.caption,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textWhite,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
