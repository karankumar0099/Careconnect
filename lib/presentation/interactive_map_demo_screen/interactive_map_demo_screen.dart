import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/floating_controls_widget.dart';
import './widgets/map_info_window_widget.dart';

class InteractiveMapDemoScreen extends StatefulWidget {
  const InteractiveMapDemoScreen({super.key});

  @override
  State<InteractiveMapDemoScreen> createState() =>
      _InteractiveMapDemoScreenState();
}

class _InteractiveMapDemoScreenState extends State<InteractiveMapDemoScreen>
    with TickerProviderStateMixin {
  GoogleMapController? _mapController;
  late AnimationController _slideAnimationController;
  late Animation<double> _slideAnimation;

  // Map state
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(37.7749, -122.4194), // San Francisco
    zoom: 12.0,
  );

  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  bool _isLocationEnabled = false;
  bool _hasActiveFilters = false;
  String _selectedCategory = 'All';
  double _radiusFilter = 5.0;
  String _urgencyFilter = 'All';
  MapType _currentMapType = MapType.normal;

  // Demo state
  final bool _isRealTimeMode = true;
  Timer? _realTimeTimer;
  final Set<String> _animatingMarkers = {};
  String? _selectedMarkerId;
  Map<String, dynamic>? _selectedRequest;

  // Search
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  // Mock data for comprehensive demo
  final List<Map<String, dynamic>> _helpRequests = [
    {
      "id": "req_001",
      "title": "Emergency prescription pickup",
      "description":
          "Need urgent medication pickup from CVS Pharmacy on Market Street",
      "category": "medical",
      "urgency": "urgent",
      "location": {"lat": 37.7849, "lng": -122.4094},
      "distance": "0.8 miles",
      "postedBy": "Sarah Johnson",
      "timePosted": "15 minutes ago",
      "status": "active",
      "reward": "\$25",
      "estimatedTime": "30 mins"
    },
    {
      "id": "req_002",
      "title": "Grocery shopping for elderly",
      "description":
          "Weekly grocery shopping assistance needed for elderly neighbor",
      "category": "elderly_care",
      "urgency": "medium",
      "location": {"lat": 37.7649, "lng": -122.4294},
      "distance": "1.2 miles",
      "postedBy": "Michael Chen",
      "timePosted": "1 hour ago",
      "status": "active",
      "reward": "\$20",
      "estimatedTime": "1.5 hours"
    },
    {
      "id": "req_003",
      "title": "Emergency ride to hospital",
      "description": "Need immediate transportation to UCSF Medical Center",
      "category": "transportation",
      "urgency": "urgent",
      "location": {"lat": 37.7949, "lng": -122.3994},
      "distance": "2.1 miles",
      "postedBy": "Emma Rodriguez",
      "timePosted": "5 minutes ago",
      "status": "active",
      "reward": "\$35",
      "estimatedTime": "20 mins"
    },
    {
      "id": "req_004",
      "title": "Dog walking service",
      "description": "Daily dog walking needed while recovering from surgery",
      "category": "pet_care",
      "urgency": "low",
      "location": {"lat": 37.7549, "lng": -122.4394},
      "distance": "3.5 miles",
      "postedBy": "David Kim",
      "timePosted": "2 hours ago",
      "status": "active",
      "reward": "\$15",
      "estimatedTime": "45 mins"
    },
    {
      "id": "req_005",
      "title": "Whole Foods delivery",
      "description": "Organic groceries needed for family dinner tonight",
      "category": "delivery",
      "urgency": "medium",
      "location": {"lat": 37.7749, "lng": -122.4494},
      "distance": "1.8 miles",
      "postedBy": "Lisa Wang",
      "timePosted": "45 minutes ago",
      "status": "active",
      "reward": "\$18",
      "estimatedTime": "1 hour"
    },
    {
      "id": "req_006",
      "title": "Tech support for senior",
      "description": "Help setting up video calling app for grandmother",
      "category": "elderly_care",
      "urgency": "low",
      "location": {"lat": 37.7450, "lng": -122.4180},
      "distance": "4.2 miles",
      "postedBy": "Alex Thompson",
      "timePosted": "3 hours ago",
      "status": "active",
      "reward": "\$30",
      "estimatedTime": "1 hour"
    },
    {
      "id": "req_007",
      "title": "Furniture moving help",
      "description": "Need assistance moving couch to new apartment",
      "category": "delivery",
      "urgency": "medium",
      "location": {"lat": 37.7650, "lng": -122.4050},
      "distance": "2.8 miles",
      "postedBy": "Jake Wilson",
      "timePosted": "30 minutes ago",
      "status": "active",
      "reward": "\$40",
      "estimatedTime": "2 hours"
    },
    {
      "id": "req_008",
      "title": "Blood pressure check",
      "description": "Regular health monitoring needed for elderly parent",
      "category": "medical",
      "urgency": "high",
      "location": {"lat": 37.7550, "lng": -122.4350},
      "distance": "3.1 miles",
      "postedBy": "Maria Santos",
      "timePosted": "1.5 hours ago",
      "status": "active",
      "reward": "\$25",
      "estimatedTime": "30 mins"
    }
  ];

  @override
  void initState() {
    super.initState();
    _slideAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: -1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _slideAnimationController,
      curve: Curves.easeOut,
    ));

    _initializeMap();
    _startRealTimeSimulation();
  }

  @override
  void dispose() {
    _slideAnimationController.dispose();
    _realTimeTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _initializeMap() {
    _createMarkers();
    _createUserLocationCircle();
  }

  void _startRealTimeSimulation() {
    if (!_isRealTimeMode) return;

    _realTimeTimer = Timer.periodic(const Duration(seconds: 8), (timer) {
      if (!mounted) return;

      _simulateNewRequest();
    });
  }

  void _simulateNewRequest() {
    final random = math.Random();
    final baseRequests = [
      {
        "title": "Last-minute babysitting",
        "category": "elderly_care",
        "urgency": "high",
        "postedBy": "Jennifer Lee",
        "reward": "\$25/hour"
      },
      {
        "title": "Flat tire assistance",
        "category": "urgent",
        "urgency": "urgent",
        "postedBy": "Robert Brown",
        "reward": "\$30"
      },
      {
        "title": "Cat feeding while away",
        "category": "pet_care",
        "urgency": "medium",
        "postedBy": "Sophie Davis",
        "reward": "\$15/day"
      }
    ];

    final newRequest = Map<String, dynamic>.from(
        baseRequests[random.nextInt(baseRequests.length)]);
    newRequest["id"] = "sim_${DateTime.now().millisecondsSinceEpoch}";
    newRequest["location"] = {
      "lat": 37.7749 + (random.nextDouble() - 0.5) * 0.1,
      "lng": -122.4194 + (random.nextDouble() - 0.5) * 0.1
    };
    newRequest["distance"] =
        "${(random.nextDouble() * 5 + 0.5).toStringAsFixed(1)} miles";
    newRequest["timePosted"] = "Just now";
    newRequest["status"] = "active";
    newRequest["estimatedTime"] = "${random.nextInt(60) + 15} mins";

    setState(() {
      _helpRequests.add(newRequest);
      _animatingMarkers.add(newRequest["id"]);
    });

    _createMarkers();

    // Remove animation flag after animation completes
    Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _animatingMarkers.remove(newRequest["id"]);
        });
      }
    });
  }

  void _createMarkers() {
    _markers.clear();

    for (var request in _helpRequests) {
      if (_shouldShowRequest(request)) {
        final markerId = MarkerId(request["id"]);
        final isAnimating = _animatingMarkers.contains(request["id"]);
        final isSelected = _selectedMarkerId == request["id"];

        final marker = Marker(
          markerId: markerId,
          position: LatLng(
            request["location"]["lat"],
            request["location"]["lng"],
          ),
          onTap: () => _onMarkerTapped(request),
          anchor: const Offset(0.5, 1.0),
        );
        _markers.add(marker);
      }
    }

    setState(() {});
  }

  bool _shouldShowRequest(Map<String, dynamic> request) {
    if (_selectedCategory != 'All' &&
        request["category"] != _selectedCategory) {
      return false;
    }
    if (_urgencyFilter != 'All' && request["urgency"] != _urgencyFilter) {
      return false;
    }
    return true;
  }

  void _onMarkerTapped(Map<String, dynamic> request) {
    setState(() {
      _selectedMarkerId = request["id"];
      _selectedRequest = request;
    });
    _createMarkers();
    _slideAnimationController.forward();
  }

  void _createUserLocationCircle() {
    if (_isLocationEnabled) {
      _circles.clear();
      _circles.add(
        Circle(
          circleId: const CircleId('user_location'),
          center: const LatLng(37.7749, -122.4194),
          radius: 100,
          fillColor: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
          strokeColor: AppTheme.lightTheme.primaryColor,
          strokeWidth: 2,
        ),
      );
      setState(() {});
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _setMapStyle();
  }

  void _setMapStyle() async {
    if (_mapController != null) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      if (isDark) {
        const String darkMapStyle = '''
        [
          {
            "elementType": "geometry",
            "stylers": [{"color": "#1a202c"}]
          },
          {
            "elementType": "labels.text.fill",
            "stylers": [{"color": "#f7fafc"}]
          },
          {
            "elementType": "labels.text.stroke",
            "stylers": [{"color": "#1a202c"}]
          }
        ]
        ''';
        await _mapController!.setMapStyle(darkMapStyle);
      }
    }
  }

  void _centerOnUserLocation() {
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          const CameraPosition(
            target: LatLng(37.7749, -122.4194),
            zoom: 15.0,
          ),
        ),
      );
      setState(() {
        _isLocationEnabled = true;
      });
      _createUserLocationCircle();
    }
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
    });
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterModal(),
    );
  }

  void _showLayersModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildLayersModal(),
    );
  }

  Widget _buildFilterModal() {
    return Container(
      height: 60.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 1.h, bottom: 2.h),
                  width: 12.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Filter Help Requests',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 3.h),

                    // Category Filter
                    Text(
                      'Category',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.h,
                      children: [
                        'All',
                        'delivery',
                        'elderly_care',
                        'medical',
                        'transportation',
                        'pet_care',
                        'urgent'
                      ]
                          .map((category) => FilterChip(
                                label: Text(_getCategoryDisplayName(category)),
                                selected: _selectedCategory == category,
                                onSelected: (selected) {
                                  setModalState(() {
                                    _selectedCategory = category;
                                  });
                                },
                              ))
                          .toList(),
                    ),
                    SizedBox(height: 3.h),

                    // Urgency Filter
                    Text(
                      'Urgency Level',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.h,
                      children: ['All', 'urgent', 'high', 'medium', 'low']
                          .map((urgency) => FilterChip(
                                label: Text(urgency.toUpperCase()),
                                selected: _urgencyFilter == urgency,
                                onSelected: (selected) {
                                  setModalState(() {
                                    _urgencyFilter = urgency;
                                  });
                                },
                              ))
                          .toList(),
                    ),
                    SizedBox(height: 3.h),

                    // Distance Filter
                    Text(
                      'Distance Radius: ${_radiusFilter.toStringAsFixed(1)} miles',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Slider(
                      value: _radiusFilter,
                      min: 1.0,
                      max: 10.0,
                      divisions: 18,
                      onChanged: (value) {
                        setModalState(() {
                          _radiusFilter = value;
                        });
                      },
                    ),
                    SizedBox(height: 4.h),

                    // Apply Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _hasActiveFilters = _selectedCategory != 'All' ||
                                _urgencyFilter != 'All' ||
                                _radiusFilter != 5.0;
                          });
                          _createMarkers();
                          Navigator.pop(context);
                        },
                        child: const Text('Apply Filters'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLayersModal() {
    return Container(
      height: 35.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: StatefulBuilder(
        builder: (context, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 1.h, bottom: 2.h),
                  width: 12.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Map Layers',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    SizedBox(height: 3.h),

                    // Map Type Selection
                    ...MapType.values.map((type) => RadioListTile<MapType>(
                          title: Text(_getMapTypeDisplayName(type)),
                          value: type,
                          groupValue: _currentMapType,
                          onChanged: (MapType? value) {
                            if (value != null) {
                              setModalState(() {
                                _currentMapType = value;
                              });
                              setState(() {
                                _currentMapType = value;
                              });
                            }
                          },
                        )),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getCategoryDisplayName(String category) {
    switch (category) {
      case 'elderly_care':
        return 'Elderly Care';
      case 'pet_care':
        return 'Pet Care';
      default:
        return category
            .split('_')
            .map((word) =>
                word.substring(0, 1).toUpperCase() + word.substring(1))
            .join(' ');
    }
  }

  String _getMapTypeDisplayName(MapType type) {
    switch (type) {
      case MapType.normal:
        return 'Normal';
      case MapType.satellite:
        return 'Satellite';
      case MapType.terrain:
        return 'Terrain';
      case MapType.hybrid:
        return 'Hybrid';
      default:
        return 'Normal';
    }
  }

  void _performSearch(String query) {
    if (query.isNotEmpty) {
      // Simulate search - find matching requests
      final matchingRequest = _helpRequests.firstWhere(
        (request) =>
            request["title"].toLowerCase().contains(query.toLowerCase()) ||
            request["postedBy"].toLowerCase().contains(query.toLowerCase()),
        orElse: () => _helpRequests.first,
      );

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              matchingRequest["location"]["lat"],
              matchingRequest["location"]["lng"],
            ),
            zoom: 16.0,
          ),
        ),
      );

      _onMarkerTapped(matchingRequest);
    }
  }

  void _closeInfoWindow() {
    setState(() {
      _selectedMarkerId = null;
      _selectedRequest = null;
    });
    _slideAnimationController.reverse();
    _createMarkers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            // Google Maps
            GoogleMap(
              onMapCreated: _onMapCreated,
              initialCameraPosition: _initialPosition,
              markers: _markers,
              circles: _circles,
              myLocationEnabled: _isLocationEnabled,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: true,
              trafficEnabled: false,
              buildingsEnabled: true,
              indoorViewEnabled: true,
              mapType: _currentMapType,
              onTap: (LatLng position) {
                if (_selectedRequest != null) {
                  _closeInfoWindow();
                }
              },
            ),

            // Search Bar (toggleable)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              top: _isSearchVisible ? 2.h : -15.h,
              left: 4.w,
              right: 4.w,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.shadowLight,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search help requests, people...',
                    prefixIcon: CustomIconWidget(
                      iconName: 'search',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      onPressed: _toggleSearch,
                      icon: CustomIconWidget(
                        iconName: 'close',
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.5.h,
                    ),
                  ),
                  onSubmitted: _performSearch,
                ),
              ),
            ),

            // Floating Controls
            FloatingControlsWidget(
              onFilterPressed: _showFilterModal,
              onLocationPressed: _centerOnUserLocation,
              onSearchPressed: _toggleSearch,
              onLayersPressed: _showLayersModal,
              isLocationActive: _isLocationEnabled,
              hasActiveFilters: _hasActiveFilters,
            ),

            // Info Window
            if (_selectedRequest != null)
              AnimatedBuilder(
                animation: _slideAnimationController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(0, _slideAnimation.value * 10.h),
                    child: Positioned(
                      bottom: 12.h,
                      left: 0,
                      right: 0,
                      child: MapInfoWindowWidget(
                        request: _selectedRequest!,
                        onViewDetails: () {
                          Navigator.pushNamed(
                              context, AppRoutes.helpRequestDetailScreen);
                        },
                        onOfferHelp: () {
                          // Show success message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Help offer sent to ${_selectedRequest!["postedBy"]}!'),
                              backgroundColor: AppTheme.successLight,
                            ),
                          );
                          _closeInfoWindow();
                        },
                        onClose: _closeInfoWindow,
                      ),
                    ),
                  );
                },
              ),

            // Demo Mode Indicator
            Positioned(
              top: 2.h,
              left: 4.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.shadowLight,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 2.w,
                      height: 2.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'LIVE DEMO',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10.sp,
                          ),
                    ),
                  ],
                ),
              ),
            ),

            // Statistics Overlay
            Positioned(
              top: 8.h,
              left: 4.w,
              child: Container(
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface
                      .withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.shadowLight,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_helpRequests.where((r) => _shouldShowRequest(r)).length} Active Requests',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${_helpRequests.where((r) => r["urgency"] == "urgent").length} Urgent',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.errorLight,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
