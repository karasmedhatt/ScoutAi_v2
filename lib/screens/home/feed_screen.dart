import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../cubits/feed/feed_cubit.dart';
import '../../cubits/feed/feed_state.dart';
import '../../widgets/post_card.dart';
import '../../theme/app_colors.dart';
import 'reels_feed.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleRefresh() async {
    await context.read<FeedCubit>().refreshFeed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset(
          'assets/images/logo.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () {
              // TODO: Navigate to messages
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Reels'),
          ],
        ),
      ),
      body: BlocBuilder<FeedCubit, FeedState>(
        builder: (context, state) {
          return TabBarView(
            controller: _tabController,
            children: [
              // Posts Tab
              RefreshIndicator(
                onRefresh: _handleRefresh,
                color: AppColors.scoutAILime,
                child: state.isLoading && state.posts.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: state.posts.length,
                        itemBuilder: (context, index) {
                          return PostCard(post: state.posts[index]);
                        },
                      ),
              ),
              
              // Reels Tab
              const ReelsFeed(),
            ],
          );
        },
      ),
    );
  }
}
