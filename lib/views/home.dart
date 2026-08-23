import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'dart:core';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';

import 'package:app/main.dart';
import 'package:app/utils/polariscode_util.dart' as util;
import 'package:app/utils/polaris_code_language.dart';
import 'package:app/utils/global.dart';

/// Home StatefulWidget - Represents the main root dashboard view.
class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<StatefulWidget> createState() => HomeState();
}

/// HomeState - Manages the interactive state, lifecycle, and responsive layout for Home screen.
class HomeState extends State<Home> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // State variables for dynamic drawers, sheets, and dialogs
  String _currentRoute = 'home';
  bool _isRefreshing = false;
  bool _drawerBarrierDismissible = true;
  double _statusHeight = 0;

  // Filter Drawer State
  String _selectedCategory = 'All';
  double _filterValue = 50.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    onDidChanged(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      onInactive(context);
    }
  }

  /// Refreshes the state cleanly
  void refresh() {
    if (mounted) {
      setState(() {});
    }
  }

  /// App Lifecycle Callback: Triggered when app enters inactive/paused state
  Future<void> onInactive(BuildContext context) async {
    debugPrint('HomeState: App entered inactive state');
  }

  /// Refresh Callback: Triggered during pull-to-refresh
  Future<void> onRefresh(BuildContext context) async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate async data fetching
    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      setState(() {
        _isRefreshing = false;
      });
      AppGlobal.showSnackBar(
        context, 
        PolarisCodeLanguage.get('refresh_success'),
      );
    }
  }

  /// Dependencies Changed Callback
  Future<void> onDidChanged(BuildContext context) async {
    debugPrint('HomeState: Dependencies changed');
  }

  /// Action Callback: Triggered when App Bar leading icon is tapped
  Future<void> onAppLeadingTap() async {
    if (_scaffoldKey.currentState != null) {
      _scaffoldKey.currentState!.openDrawer();
    }
  }

  /// Action Callback: Triggered when App Bar action icon is tapped
  Future<void> onAppActionTap() async {
    if (_scaffoldKey.currentState != null) {
      _scaffoldKey.currentState!.openEndDrawer();
    }
  }

  /// Opens the Quick Action Bottom Sheet
  void showQuickActionBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                PolarisCodeLanguage.get('quick_actions'),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 16.h),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEEF2FF),
                  child: Icon(Icons.add_task, color: AppGlobal.primaryColor),
                ),
                title: const Text('Create New Task'),
                subtitle: const Text('Assign tasks to team members'),
                onTap: () {
                  Navigator.pop(modalContext);
                  AppGlobal.showSnackBar(context, 'Task creation modal opened');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFECFDF5),
                  child: Icon(Icons.cloud_upload_outlined, color: AppGlobal.accentColor),
                ),
                title: const Text('Upload Document'),
                subtitle: const Text('Import analytics reports or CSV data'),
                onTap: () {
                  Navigator.pop(modalContext);
                  AppGlobal.showSnackBar(context, 'Document upload triggered');
                },
              ),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFFEF3C7),
                  child: Icon(Icons.analytics_outlined, color: AppGlobal.warning),
                ),
                title: const Text('Export Analytics'),
                subtitle: const Text('Download PDF or Excel summary'),
                onTap: () {
                  Navigator.pop(modalContext);
                  AppGlobal.showSnackBar(context, 'Export process started');
                },
              ),
              SizedBox(height: 12.h),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    _statusHeight = MediaQuery.of(context).padding.top;
    final bool isTablet = util.isTablet(context);
    final appState = Provider.of<AppStateNotifier>(context);

    return Scaffold(
      key: _scaffoldKey,
      // AppBar
      appBar: AppBar(
        toolbarHeight: isTablet ? 70.0 : 60.0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0.0,
        titleSpacing: 16.w,
        leading: IconButton(
          icon: Icon(isTablet ? Icons.dashboard_outlined : Icons.menu, color: Colors.white),
          onPressed: onAppLeadingTap,
          tooltip: 'Menu',
        ),
        title: Text(
          PolarisCodeLanguage.get('home_title'),
          style: TextStyle(
            color: Colors.white,
            fontSize: isTablet ? 20.sp : 17.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          // Search Icon Action
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              showSearch(
                context: context,
                delegate: _DashboardSearchDelegate(),
              );
            },
          ),
          // Notifications Action with Badge
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.white),
                onPressed: () {
                  appState.clearNotifications();
                  AppGlobal.showSnackBar(context, 'Notifications marked as read');
                },
              ),
              if (appState.unreadNotifications > 0)
                Positioned(
                  right: 8,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppGlobal.error,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${appState.unreadNotifications}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          // Filter EndDrawer Action
          IconButton(
            icon: const Icon(Icons.tune, color: Colors.white),
            onPressed: onAppActionTap,
            tooltip: 'Filter Data',
          ),
          SizedBox(width: 8.w),
        ],
      ),

      // Navigation Drawer (Left)
      drawer: _buildNavigationDrawer(context, appState),

      // End Drawer (Right - Data Filters)
      endDrawer: _buildFilterEndDrawer(context),

      // Floating Quick Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: showQuickActionBottomSheet,
        backgroundColor: AppGlobal.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Actions', style: TextStyle(color: Colors.white)),
      ),

      // Main Responsive Body
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => onRefresh(context),
          color: AppGlobal.primaryColor,
          child: Row(
            children: [
              // Permanent side rail for Tablet/Desktop displays
              if (isTablet) ...[
                _buildSideRail(context, appState),
                const VerticalDivider(thickness: 1, width: 1),
              ],
              
              // Main Dashboard Area
              Expanded(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Theme.of(context).colorScheme.surface,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(isTablet ? 24.w : 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome Banner Card
                        _buildWelcomeBanner(context, appState),
                        SizedBox(height: 20.h),

                        // KPI Overview Grid Cards
                        Text(
                          'Performance Summary',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        _buildKpiGrid(context, isTablet),

                        SizedBox(height: 24.h),

                        // Active Projects List
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              PolarisCodeLanguage.get('active_projects'),
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                AppGlobal.showSnackBar(context, 'Navigating to project list...');
                              },
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        _buildProjectList(context),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the left-hand navigation drawer
  Widget _buildNavigationDrawer(BuildContext context, AppStateNotifier appState) {
    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              color: AppGlobal.primaryColor,
            ),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                'PA',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppGlobal.primaryColor,
                ),
              ),
            ),
            accountName: const Text(
              'Polaris Administrator',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: const Text('admin@polariscode.dev'),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: Text(PolarisCodeLanguage.get('nav_home')),
            selected: _currentRoute == 'home',
            selectedTileColor: AppGlobal.primaryColor.withOpacity(0.1),
            selectedColor: AppGlobal.primaryColor,
            onTap: () {
              setState(() => _currentRoute = 'home');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.analytics_outlined),
            title: Text(PolarisCodeLanguage.get('nav_analytics')),
            selected: _currentRoute == 'analytics',
            selectedTileColor: AppGlobal.primaryColor.withOpacity(0.1),
            selectedColor: AppGlobal.primaryColor,
            onTap: () {
              setState(() => _currentRoute = 'analytics');
              Navigator.pop(context);
              AppGlobal.showSnackBar(context, 'Analytics section selected');
            },
          ),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: Text(PolarisCodeLanguage.get('nav_messages')),
            trailing: Chip(
              label: Text('${appState.unreadNotifications}'),
              backgroundColor: AppGlobal.primaryLight.withOpacity(0.2),
              padding: EdgeInsets.zero,
            ),
            onTap: () {
              Navigator.pop(context);
              AppGlobal.showSnackBar(context, 'Messages opened');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark Mode'),
            trailing: Switch(
              value: appState.isDarkMode,
              activeColor: AppGlobal.primaryColor,
              onChanged: (_) => appState.toggleTheme(),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: Text(PolarisCodeLanguage.get('nav_settings')),
            onTap: () {
              Navigator.pop(context);
              AppGlobal.showSnackBar(context, 'Settings opened');
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppGlobal.error),
            title: Text(
              PolarisCodeLanguage.get('nav_logout'),
              style: const TextStyle(color: AppGlobal.error, fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(context);
              AppGlobal.showSnackBar(context, 'Logged out successfully');
            },
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  /// Builds the right-hand filter EndDrawer
  Widget _buildFilterEndDrawer(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    PolarisCodeLanguage.get('filter_title'),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              SizedBox(height: 16.h),
              Text(
                'Category',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                children: ['All', 'Finance', 'Engineering', 'Marketing'].map((cat) {
                  final bool isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppGlobal.primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Theme.of(context).colorScheme.onSurface,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedCategory = cat);
                      }
                    },
                  );
                }).toList(),
              ),
              SizedBox(height: 24.h),
              Text(
                'Threshold Range (${_filterValue.toInt()}%)',
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
              ),
              Slider(
                value: _filterValue,
                min: 0.0,
                max: 100.0,
                divisions: 10,
                activeColor: AppGlobal.primaryColor,
                onChanged: (val) {
                  setState(() => _filterValue = val);
                },
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppGlobal.primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    AppGlobal.showSnackBar(
                      context, 
                      'Filter applied: $_selectedCategory (${_filterValue.toInt()}%)',
                    );
                  },
                  child: Text(
                    PolarisCodeLanguage.get('apply_filters'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds permanent tablet navigation side rail
  Widget _buildSideRail(BuildContext context, AppStateNotifier appState) {
    return NavigationRail(
      selectedIndex: 0,
      onDestinationSelected: (int index) {
        AppGlobal.showSnackBar(context, 'Navigated to menu item $index');
      },
      labelType: NavigationRailLabelType.selected,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard, color: AppGlobal.primaryColor),
          label: Text('Overview'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.analytics_outlined),
          selectedIcon: Icon(Icons.analytics, color: AppGlobal.primaryColor),
          label: Text('Analytics'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people, color: AppGlobal.primaryColor),
          label: Text('Team'),
        ),
      ],
    );
  }

  /// Builds top welcome banner card
  Widget _buildWelcomeBanner(BuildContext context, AppStateNotifier appState) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppGlobal.primaryColor, AppGlobal.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppGlobal.primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, Admin! 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            PolarisCodeLanguage.get('system_status'),
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds KPI Summary Cards Grid
  Widget _buildKpiGrid(BuildContext context, bool isTablet) {
    final List<Map<String, dynamic>> kpis = [
      {
        'title': PolarisCodeLanguage.get('revenue_growth'),
        'value': util.formatCurrency(48250),
        'change': '+14.2%',
        'isPositive': true,
        'icon': Icons.attach_money,
        'color': AppGlobal.primaryColor,
      },
      {
        'title': PolarisCodeLanguage.get('active_projects'),
        'value': '32',
        'change': '+4 new',
        'isPositive': true,
        'icon': Icons.folder_open,
        'color': AppGlobal.accentColor,
      },
      {
        'title': PolarisCodeLanguage.get('team_members'),
        'value': '128',
        'change': '98% active',
        'isPositive': true,
        'icon': Icons.groups_outlined,
        'color': AppGlobal.info,
      },
      {
        'title': 'Completion Rate',
        'value': '94.8%',
        'change': '-1.2%',
        'isPositive': false,
        'icon': Icons.verified_outlined,
        'color': AppGlobal.warning,
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kpis.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 4 : 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        childAspectRatio: isTablet ? 1.4 : 1.3,
      ),
      itemBuilder: (context, index) {
        final kpi = kpis[index];
        return Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.grey.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 18.r,
                    backgroundColor: (kpi['color'] as Color).withOpacity(0.1),
                    child: Icon(kpi['icon'] as IconData, color: kpi['color'] as Color, size: 20.sp),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: (kpi['isPositive'] as bool ? AppGlobal.success : AppGlobal.error).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      kpi['change'] as String,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                        color: kpi['isPositive'] as bool ? AppGlobal.success : AppGlobal.error,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kpi['value'] as String,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    kpi['title'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppGlobal.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Builds active projects list
  Widget _buildProjectList(BuildContext context) {
    final constUuid = const Uuid();
    final List<Map<String, String>> projects = [
      {
        'id': constUuid.v4().substring(0, 8),
        'name': 'Mobile Banking App Redesign',
        'status': 'In Progress',
        'progress': '75%',
      },
      {
        'id': constUuid.v4().substring(0, 8),
        'name': 'Cloud Infrastructure Migration',
        'status': 'Completed',
        'progress': '100%',
      },
      {
        'id': constUuid.v4().substring(0, 8),
        'name': 'AI Recommendation Engine',
        'status': 'Planning',
        'progress': '20%',
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: projects.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final item = projects[index];
        final bool isDone = item['status'] == 'Completed';

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
            side: BorderSide(color: Colors.grey.withOpacity(0.15)),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isDone
                  ? AppGlobal.success.withOpacity(0.1)
                  : AppGlobal.primaryColor.withOpacity(0.1),
              child: Icon(
                isDone ? Icons.check_circle_outline : Icons.work_outline,
                color: isDone ? AppGlobal.success : AppGlobal.primaryColor,
              ),
            ),
            title: Text(
              item['name']!,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('ID: ${item['id']} • Progress: ${item['progress']}'),
            trailing: Chip(
              label: Text(
                item['status']!,
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
              backgroundColor: isDone
                  ? AppGlobal.success
                  : (item['status'] == 'In Progress' ? AppGlobal.info : AppGlobal.warning),
            ),
          ),
        );
      },
    );
  }
}

/// Search Delegate for Dashboard Top Bar
class _DashboardSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, ''),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return Center(
      child: Text('Search Results for "$query"'),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = ['Analytics Report', 'Revenue Growth', 'User Accounts', 'API Settings']
        .where((s) => s.toLowerCase().contains(query.toLowerCase()))
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const Icon(Icons.search),
          title: Text(suggestions[index]),
          onTap: () {
            query = suggestions[index];
            showResults(context);
          },
        );
      },
    );
  }
}
