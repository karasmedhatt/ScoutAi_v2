import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../utils/dummy_data.dart';
import '../../widgets/user_avatar.dart';

class NetworkScreen extends StatefulWidget {
  const NetworkScreen({super.key});

  @override
  State<NetworkScreen> createState() => _NetworkScreenState();
}

class _NetworkScreenState extends State<NetworkScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Connections'),
            Tab(text: 'Requests'),
            Tab(text: 'Suggestions'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildConnectionsTab(),
          _buildRequestsTab(),
          _buildSuggestionsTab(),
        ],
      ),
    );
  }

  Widget _buildConnectionsTab() {
    final connections = DummyData.users.take(3).toList();
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: connections.length,
      itemBuilder: (context, index) {
        final user = connections[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: UserAvatar(
              imageUrl: user.profileImage,
              name: user.name,
              role: user.role,
              size: 50,
            ),
            title: Text(user.name),
            subtitle: Text(user.roleDisplayName),
            trailing: IconButton(
              icon: const Icon(Icons.message),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Message ${user.name}')),
                );
              },
            ),
            onTap: () {
              // TODO: Navigate to profile
            },
          ),
        );
      },
    );
  }

  Widget _buildRequestsTab() {
    final requests = DummyData.users.skip(3).take(2).toList();
    
    if (requests.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: AppColors.textGrey),
            SizedBox(height: 16),
            Text('No pending requests'),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final user = requests[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  children: [
                    UserAvatar(
                      imageUrl: user.profileImage,
                      name: user.name,
                      role: user.role,
                      size: 50,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            user.roleDisplayName,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (user.bio != null)
                            Text(
                              user.bio!,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Accepted ${user.name}\'s request')),
                          );
                        },
                        child: const Text('Accept'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Declined ${user.name}\'s request')),
                          );
                        },
                        child: const Text('Decline'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuggestionsTab() {
    final suggestions = DummyData.users;
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final user = suggestions[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                UserAvatar(
                  imageUrl: user.profileImage,
                  name: user.name,
                  role: user.role,
                  size: 50,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        user.roleDisplayName,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (user.position != null)
                        Text(
                          user.position!,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.scoutAILime,
                          ),
                        ),
                    ],
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Connection request sent to ${user.name}')),
                    );
                  },
                  child: const Text('Connect'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
