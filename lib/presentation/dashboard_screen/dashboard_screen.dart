import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:careconnect/core/services/mongo_service.dart';
import '../../core/app_export.dart';
import './widgets/filter_chip_widget.dart';
import './widgets/help_request_card_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();

  // Real-time data stream (from Mongo)
  Stream<List<Map<String, dynamic>>>? _requestsStream;

  String _activeFilter = 'All';
  int _selectedTabIndex = 0;

  final List<String> _filters = [
    'All',
    'Urgent',
    'Medical',
    'Food',
    'Transport',
    'Supplies'
  ];

  @override
  void initState() {
    super.initState();
    _startStream();
  }

  void _startStream() async {
    // Ensure Mongo is ready before streaming
    await MongoService.instance.initialize();
    if (mounted) {
      setState(() {
        _requestsStream = MongoService.instance.getHelpRequestsStream();
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleFilter(String filterName) {
    setState(() {
      _activeFilter = (_activeFilter == filterName) ? 'All' : filterName;
    });
  }

  void _onBottomNavTap(int index) {
    if (index == _selectedTabIndex) return;

    setState(() => _selectedTabIndex = index);

    switch (index) {
      case 0: // Home
        break;
      case 1: // Map
        // Navigator.pushReplacementNamed(context, AppRoutes.mapViewScreen);
        break;
      case 2: // Create
        Navigator.pushNamed(context, AppRoutes.createHelpRequestScreen);
        break;
      case 3: // Messages
        Navigator.pushReplacementNamed(context, AppRoutes.messagesScreen);
        break;
      case 4: // Profile
        Navigator.pushReplacementNamed(context, AppRoutes.profileSetupScreen);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            _buildAppBar(context),
            SliverToBoxAdapter(
              child: _buildFilters(),
            ),
          ],
          body: _requestsStream == null
              ? _buildLoadingState() // Initial loading before stream sets up
              : StreamBuilder<List<Map<String, dynamic>>>(
                  stream: _requestsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      // If we have data from a previous yield, show it?
                      // No, simpler to show loading or empty.
                      // But generally StreamBuilder keeps last data.
                      // Assuming standard behavior.
                      if (!snapshot.hasData) return _buildLoadingState();
                    }

                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return _buildEmptyState();
                    }

                    // Apply Filter
                    List<Map<String, dynamic>> requests = snapshot.data!;
                    if (_activeFilter != 'All') {
                      requests = requests.where((req) {
                        if (_activeFilter == 'Urgent') {
                          return req['isUrgent'] == true;
                        }
                        return req['category'] == _activeFilter;
                      }).toList();
                    }

                    if (requests.isEmpty) {
                      return _buildEmptyState();
                    }

                    return ListView.builder(
                      padding: EdgeInsets.only(bottom: 10.h),
                      itemCount: requests.length,
                      itemBuilder: (context, index) {
                        return HelpRequestCardWidget(
                          request: requests[index],
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.helpRequestDetailScreen,
                              arguments: requests[index],
                            );
                          },
                          onMessage: () {},
                          onOfferHelp: () {},
                          onShare: () {},
                        );
                      },
                    );
                  },
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () =>
            Navigator.pushNamed(context, AppRoutes.createHelpRequestScreen),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        elevation: 4,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context) {
    return SliverAppBar(
      floating: true,
      pinned: true,
      elevation: 0,
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      title: Row(
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 32,
            width: 32,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.health_and_safety, color: Colors.blue),
          ),
          const SizedBox(width: 12),
          Text(
            'CareConnect',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            // Search functionality
          },
        ),
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.notificationScreen);
              },
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        IconButton(
          icon: CircleAvatar(
            backgroundColor: Colors.grey.shade200,
            radius: 14,
            child: const Icon(Icons.person, size: 16, color: Colors.grey),
          ),
          onPressed: () {
            Navigator.pushNamed(context, AppRoutes.settingsScreen);
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildFilters() {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 10),
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _activeFilter == filter;

          return FilterChipWidget(
            label: filter,
            isActive: isSelected,
            count: 0,
            onTap: () => _toggleFilter(filter),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: EdgeInsets.all(5.w),
      itemCount: 3,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Container(
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(10),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 64,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          Text(
            'No requests found',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _toggleFilter('All'),
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return NavigationBar(
      selectedIndex: _selectedTabIndex,
      onDestinationSelected: _onBottomNavTap,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.map_outlined),
          selectedIcon: Icon(Icons.map),
          label: 'Map',
        ),
        NavigationDestination(
          icon: SizedBox.shrink(), // Placeholder for FAB
          label: '',
        ),
        NavigationDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: 'Messages',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }
}
