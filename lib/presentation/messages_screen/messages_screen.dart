import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/conversation_card_widget.dart';
import './widgets/empty_conversations_widget.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  bool _isSearching = false;
  int _currentIndex = 2; // Messages tab is active

  // Mock conversation data
  final List<Map<String, dynamic>> _allConversations = [
    {
      "id": "1",
      "userId": "user_001",
      "userName": "Sarah Johnson",
      "userAvatar":
          "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage":
          "Thank you so much for helping with the groceries! You're a lifesaver.",
      "timestamp": DateTime.now().subtract(Duration(minutes: 15)),
      "unreadCount": 2,
      "isOnline": true,
      "isPinned": true,
      "isMuted": false,
      "messageStatus": "read",
      "helpRequestType": "Grocery Delivery"
    },
    {
      "id": "2",
      "userId": "user_002",
      "userName": "Michael Chen",
      "userAvatar":
          "https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage":
          "I'm running about 10 minutes late, but I'll be there soon!",
      "timestamp": DateTime.now().subtract(Duration(hours: 2)),
      "unreadCount": 0,
      "isOnline": false,
      "isPinned": false,
      "isMuted": false,
      "messageStatus": "delivered",
      "helpRequestType": "Transportation"
    },
    {
      "id": "3",
      "userId": "user_003",
      "userName": "Emma Rodriguez",
      "userAvatar":
          "https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage":
          "The prescription has been picked up. Should I drop it off now?",
      "timestamp": DateTime.now().subtract(Duration(hours: 4)),
      "unreadCount": 1,
      "isOnline": true,
      "isPinned": false,
      "isMuted": false,
      "messageStatus": "sent",
      "helpRequestType": "Medicine Delivery"
    },
    {
      "id": "4",
      "userId": "user_004",
      "userName": "Robert Wilson",
      "userAvatar":
          "https://images.pexels.com/photos/1043471/pexels-photo-1043471.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage":
          "My grandmother really appreciated your visit today. Thank you!",
      "timestamp": DateTime.now().subtract(Duration(days: 1)),
      "unreadCount": 0,
      "isOnline": false,
      "isPinned": false,
      "isMuted": true,
      "messageStatus": "read",
      "helpRequestType": "Elderly Care"
    },
    {
      "id": "5",
      "userId": "user_005",
      "userName": "Lisa Thompson",
      "userAvatar":
          "https://images.pexels.com/photos/1181686/pexels-photo-1181686.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage":
          "Are you still available to help with moving this weekend?",
      "timestamp": DateTime.now().subtract(Duration(days: 2)),
      "unreadCount": 3,
      "isOnline": true,
      "isPinned": false,
      "isMuted": false,
      "messageStatus": "delivered",
      "helpRequestType": "Moving Help"
    },
    {
      "id": "6",
      "userId": "user_006",
      "userName": "David Park",
      "userAvatar":
          "https://images.pexels.com/photos/1212984/pexels-photo-1212984.jpeg?auto=compress&cs=tinysrgb&w=400",
      "lastMessage": "Perfect! I'll meet you at the community center at 3 PM.",
      "timestamp": DateTime.now().subtract(Duration(days: 3)),
      "unreadCount": 0,
      "isOnline": false,
      "isPinned": false,
      "isMuted": false,
      "messageStatus": "read",
      "helpRequestType": "Community Event"
    }
  ];

  List<Map<String, dynamic>> get _filteredConversations {
    if (_searchQuery.isEmpty) {
      return _sortConversations(_allConversations);
    }

    final filtered = _allConversations.where((conversation) {
      final userName = (conversation["userName"] as String).toLowerCase();
      final lastMessage = (conversation["lastMessage"] as String).toLowerCase();
      final helpType =
          (conversation["helpRequestType"] as String).toLowerCase();
      final query = _searchQuery.toLowerCase();

      return userName.contains(query) ||
          lastMessage.contains(query) ||
          helpType.contains(query);
    }).toList();

    return _sortConversations(filtered);
  }

  List<Map<String, dynamic>> _sortConversations(
      List<Map<String, dynamic>> conversations) {
    final sorted = List<Map<String, dynamic>>.from(conversations);

    // Sort by pinned first, then by timestamp
    sorted.sort((a, b) {
      final aPinned = a["isPinned"] as bool;
      final bPinned = b["isPinned"] as bool;

      if (aPinned && !bPinned) return -1;
      if (!aPinned && bPinned) return 1;

      final aTime = a["timestamp"] as DateTime;
      final bTime = b["timestamp"] as DateTime;
      return bTime.compareTo(aTime);
    });

    return sorted;
  }

  int get _totalUnreadCount {
    return _allConversations.fold(0, (sum, conversation) {
      return sum + (conversation["unreadCount"] as int);
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  Future<void> _onRefresh() async {
    // Simulate network delay
    await Future.delayed(Duration(seconds: 1));

    // In real app, this would fetch latest conversations
    setState(() {
      // Update timestamps to simulate new activity
    });
  }

  void _onConversationTap(Map<String, dynamic> conversation) {
    Navigator.pushNamed(
      context,
      '/chat-detail-screen',
      arguments: conversation,
    );
  }

  void _onConversationLongPress(Map<String, dynamic> conversation) {
    _showConversationOptions(conversation);
  }

  void _showConversationOptions(Map<String, dynamic> conversation) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4,
              margin: EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _buildOptionTile(
              icon: conversation["isPinned"] ? 'push_pin' : 'push_pin_outlined',
              title: conversation["isPinned"] ? 'Unpin' : 'Pin',
              onTap: () => _togglePin(conversation),
            ),
            _buildOptionTile(
              icon: conversation["isMuted"] ? 'volume_up' : 'volume_off',
              title: conversation["isMuted"] ? 'Unmute' : 'Mute',
              onTap: () => _toggleMute(conversation),
            ),
            _buildOptionTile(
              icon: 'archive',
              title: 'Archive',
              onTap: () => _archiveConversation(conversation),
            ),
            _buildOptionTile(
              icon: 'delete',
              title: 'Delete',
              onTap: () => _deleteConversation(conversation),
              isDestructive: true,
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required String icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon,
        color: isDestructive
            ? AppTheme.lightTheme.colorScheme.error
            : AppTheme.lightTheme.colorScheme.onSurface,
        size: 24,
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
          color: isDestructive
              ? AppTheme.lightTheme.colorScheme.error
              : AppTheme.lightTheme.colorScheme.onSurface,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  void _togglePin(Map<String, dynamic> conversation) {
    setState(() {
      conversation["isPinned"] = !(conversation["isPinned"] as bool);
    });
  }

  void _toggleMute(Map<String, dynamic> conversation) {
    setState(() {
      conversation["isMuted"] = !(conversation["isMuted"] as bool);
    });
  }

  void _archiveConversation(Map<String, dynamic> conversation) {
    // Show confirmation and archive
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Conversation archived'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            // Restore conversation
          },
        ),
      ),
    );
  }

  void _deleteConversation(Map<String, dynamic> conversation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Conversation'),
        content: Text(
            'Are you sure you want to delete this conversation? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _allConversations
                    .removeWhere((c) => c["id"] == conversation["id"]);
              });
            },
            child: Text(
              'Delete',
              style: TextStyle(color: AppTheme.lightTheme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _startNewConversation() {
    // Navigate to contact selection or help request list
    Navigator.pushNamed(context, '/new-conversation-screen');
  }

  void _onBottomNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard-screen');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/map-view-screen');
        break;
      case 2:
        // Already on messages screen
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/profile-setup-screen');
        break;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search conversations...',
                  border: InputBorder.none,
                  hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                style: AppTheme.lightTheme.textTheme.bodyLarge,
                onChanged: _onSearchChanged,
              )
            : Text(
                'Messages',
                style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            icon: CustomIconWidget(
              iconName: _isSearching ? 'close' : 'search',
              color: AppTheme.lightTheme.colorScheme.onSurface,
              size: 24,
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: _filteredConversations.isEmpty
          ? EmptyConversationsWidget(
              onStartConversation: _startNewConversation,
            )
          : RefreshIndicator(
              onRefresh: _onRefresh,
              color: AppTheme.lightTheme.colorScheme.primary,
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.symmetric(vertical: 1.h),
                itemCount: _filteredConversations.length,
                itemBuilder: (context, index) {
                  final conversation = _filteredConversations[index];
                  return ConversationCardWidget(
                    conversation: conversation,
                    onTap: () => _onConversationTap(conversation),
                    onLongPress: () => _onConversationLongPress(conversation),
                    onArchive: () => _archiveConversation(conversation),
                    onDelete: () => _deleteConversation(conversation),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _startNewConversation,
        backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
        child: CustomIconWidget(
          iconName: 'add_comment',
          color: AppTheme.lightTheme.colorScheme.onTertiary,
          size: 24,
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTap,
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        selectedItemColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedItemColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        elevation: 8,
        items: [
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'home',
              color: _currentIndex == 0
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'map',
              color: _currentIndex == 1
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                CustomIconWidget(
                  iconName: 'message',
                  color: _currentIndex == 2
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
                if (_totalUnreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        _totalUnreadCount > 99
                            ? '99+'
                            : _totalUnreadCount.toString(),
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onError,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: CustomIconWidget(
              iconName: 'person',
              color: _currentIndex == 3
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
