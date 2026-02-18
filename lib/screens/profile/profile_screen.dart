import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:scoutai/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:scoutai/features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../theme/app_colors.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/stat_card.dart';

class ProfileScreen extends StatefulWidget {
  final User? user; // If null, show current user's profile

  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final user =
            widget.user ?? (state is AuthAuthenticated ? state.user : null);

        if (user == null) {
          return const Center(child: Text('No user data'));
        }

        final currentUser = state is AuthAuthenticated ? state.user : null;
        final isOwnProfile =
            widget.user == null || widget.user?.id == currentUser?.id;

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              // App Bar with Cover Image
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Cover Image
                      user.coverImage != null
                          ? Image.network(
                              user.coverImage!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: AppColors.surfaceDark,
                                  child: const Icon(
                                    Icons.image,
                                    size: 48,
                                    color: AppColors.textGrey,
                                  ),
                                );
                              },
                            )
                          : Container(
                              color: AppColors.deepBlack,
                            ),
                      // Gradient Overlay
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.deepBlack.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  if (isOwnProfile)
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        _showSettingsMenu(context);
                      },
                    ),
                ],
              ),

              // Profile Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Picture & Info
                      Row(
                        children: [
                          UserAvatar(
                            imageUrl: user.profileImage,
                            name: user.name,
                            role: user.role,
                            size: 80,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                Text(
                                  user.roleDisplayName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.scoutAILime,
                                      ),
                                ),
                                if (user.experience > 0)
                                  Text(
                                    '${user.experience} years experience',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Action Buttons
                      if (isOwnProfile)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              context.push('/edit-profile', extra: user);
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Profile'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  // TODO: Connect
                                },
                                icon: const Icon(Icons.person_add),
                                label: const Text('Connect'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  // TODO: Message
                                },
                                icon: const Icon(Icons.message),
                                label: const Text('Message'),
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 24),

                      // Player-specific Physical Attributes
                      if (user.role == UserRole.player &&
                          user.height != null) ...[
                        Text(
                          'Physical Attributes',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceDark,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.surfaceLight,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Icon(Icons.height,
                                      color: AppColors.scoutAILime),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${user.height} cm',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Height',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              if (user.weight != null)
                                Column(
                                  children: [
                                    const Icon(Icons.fitness_center,
                                        color: AppColors.scoutAILime),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${user.weight} kg',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Weight',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              if (user.position != null)
                                Column(
                                  children: [
                                    const Icon(Icons.sports_soccer,
                                        color: AppColors.scoutAILime),
                                    const SizedBox(height: 4),
                                    Text(
                                      user.position!,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Position',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Stats
                      Text(
                        'Statistics',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.visibility,
                              label: 'Profile Views',
                              value: _formatCount(user.profileViews),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.people,
                              label: 'Connections',
                              value: _formatCount(user.connectionCount),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.article,
                              label: 'Posts',
                              value: user.postCount.toString(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icon: Icons.video_library,
                              label: 'Reels',
                              value: user.reelCount.toString(),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Bio
                      if (user.bio != null) ...[
                        Text(
                          'About',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.bio!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Skills
                      if (user.skills != null && user.skills!.isNotEmpty) ...[
                        Text(
                          'Skills',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: user.skills!.map((skill) {
                            return Chip(
                              label: Text(skill),
                              backgroundColor: AppColors.surfaceDark,
                              side: BorderSide(color: AppColors.surfaceLight),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Achievements
                      if (user.achievements != null &&
                          user.achievements!.isNotEmpty) ...[
                        Text(
                          'Achievements',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        ...user.achievements!.map((achievement) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  color: AppColors.scoutAILime,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    achievement,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),

              // Tabs
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverAppBarDelegate(
                  TabBar(
                    controller: _tabController,
                    tabs: const [
                      Tab(text: 'About'),
                      Tab(text: 'Posts'),
                      Tab(text: 'Reels'),
                      Tab(text: 'Teams'),
                    ],
                  ),
                ),
              ),

              // Tab Content
              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAboutTab(user),
                    _buildPostsTab(),
                    _buildReelsTab(),
                    _buildTeamsTab(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  Widget _buildAboutTab(User user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (user.role == UserRole.player) ...[
            if (user.club != null) _buildInfoRow('Club', user.club!),
            if (user.jerseyNumber != null)
              _buildInfoRow('Jersey Number', '#${user.jerseyNumber}'),
            if (user.country != null) _buildInfoRow('Country', user.country!),
          ],
          if (user.role != UserRole.player) ...[
            if (user.certifications != null && user.certifications!.isNotEmpty)
              _buildInfoRow('Certifications', user.certifications!.join(', ')),
            if (user.associationId != null)
              _buildInfoRow('Association ID', user.associationId!),
          ],
          _buildInfoRow('Email', user.email),
          if (user.phone != null) _buildInfoRow('Phone', user.phone!),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textWhite,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab() {
    return const Center(
      child: Text('Posts will appear here'),
    );
  }

  Widget _buildReelsTab() {
    return const Center(
      child: Text('Reels will appear here'),
    );
  }

  Widget _buildTeamsTab() {
    return const Center(
      child: Text('Teams will appear here'),
    );
  }

  void _showSettingsMenu(BuildContext context) {
    final authCubit = context.read<AuthCubit>();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.bookmark),
                title: const Text('Saved Posts'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Saved posts coming soon')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.security),
                title: const Text('Privacy & Policy'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.help),
                title: const Text('Help & FAQs'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.error),
                title: const Text('Logout',
                    style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  authCubit.logout();
                  context.go('/login');
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.deepBlack,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
