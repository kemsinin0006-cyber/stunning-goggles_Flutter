import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app/utils/global.dart';
import 'package:app/utils/polariscode_util.dart' as util;
import 'package:app/views/home.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientation and status bar color styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateNotifier()),
      ],
      child: const PolarisApp(),
    ),
  );
}

/// Global Application State Notifier
class AppStateNotifier extends ChangeNotifier {
  bool _isDarkMode = false;
  int _unreadNotifications = 3;
  String _selectedNavRoute = 'home';

  bool get isDarkMode => _isDarkMode;
  int get unreadNotifications => _unreadNotifications;
  String get selectedNavRoute => _selectedNavRoute;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void setSelectedRoute(String route) {
    _selectedNavRoute = route;
    notifyListeners();
  }

  void clearNotifications() {
    _unreadNotifications = 0;
    notifyListeners();
  }
}

class PolarisApp extends StatelessWidget {
  const PolarisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateNotifier>(
      builder: (context, appState, child) {
        return ScreenUtilInit(
          // Design baseline size (Mobile 375x812, Tablet 1024x768)
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              title: AppGlobal.appName,
              debugShowCheckedModeBanner: false,
              themeMode: appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
              theme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppGlobal.primaryColor,
                  brightness: Brightness.light,
                  primary: AppGlobal.primaryColor,
                  surface: AppGlobal.surfaceLight,
                  onSurface: AppGlobal.textPrimary,
                ),
                scaffoldBackgroundColor: AppGlobal.backgroundLight,
                appBarTheme: const AppBarTheme(
                  backgroundColor: AppGlobal.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  centerTitle: true,
                ),
              ),
              darkTheme: ThemeData(
                useMaterial3: true,
                colorScheme: ColorScheme.fromSeed(
                  seedColor: AppGlobal.primaryColor,
                  brightness: Brightness.dark,
                  primary: AppGlobal.primaryColor,
                  surface: AppGlobal.surfaceDark,
                  onSurface: AppGlobal.textLight,
                ),
                scaffoldBackgroundColor: AppGlobal.backgroundDark,
                appBarTheme: const AppBarTheme(
                  backgroundColor: AppGlobal.surfaceDark,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  centerTitle: true,
                ),
              ),
              home: Home(),
            );
          },
        );
      },
    );
  }
}
