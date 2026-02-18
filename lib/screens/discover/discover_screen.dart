import 'package:flutter/material.dart';
import 'package:scoutai/features/auth/domain/entities/user.dart';
import 'package:scoutai/models/user_model.dart';
import '../../theme/app_colors.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/user_avatar.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedPosition = 'All';

  final List<String> positions = [
    'All',
    'Forward',
    'Midfielder',
    'Defender',
    'Goalkeeper'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Talent'),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search players, coaches, scouts...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    _showFilterSheet(context);
                  },
                ),
              ),
            ),
          ),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: positions.map((position) {
                final isSelected = _selectedPosition == position;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(position),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPosition = position;
                      });
                    },
                    backgroundColor: AppColors.surfaceDark,
                    selectedColor: const Color.fromARGB(76, 185, 216, 46),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppColors.pureBlack
                          : AppColors.textWhite,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // Suggested Connections Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome,
                    color: AppColors.scoutAILime, size: 20),
                const SizedBox(width: 8),
                Text(
                  'AI-Powered Suggestions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // User Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: DummyData.users.length,
              itemBuilder: (context, index) {
                final user = DummyData.users[index];

                // Filter by position if not "All"
                if (_selectedPosition != 'All' &&
                    user.role == UserRole.player &&
                    user.position != _selectedPosition) {
                  return const SizedBox.shrink();
                }

                return Card(
                  child: InkWell(
                    onTap: () {
                      // TODO: Navigate to user profile
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('View ${user.name}\'s profile')),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          UserAvatar(
                            imageUrl: user.profileImage,
                            name: user.name,
                            role: user.role,
                            size: 60,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            user.name,
                            style: Theme.of(context).textTheme.titleSmall,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              user.roleDisplayName,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.scoutAILime,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (user.position != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              user.position!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          'Connection request sent to ${user.name}')),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                              ),
                              child: const Text('Connect'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filters',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.location_on),
                  title: const Text('Location'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Location filter coming soon')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.work),
                  title: const Text('Experience Level'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Experience filter coming soon')),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.shield),
                  title: const Text('Club'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Club filter coming soon')),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
