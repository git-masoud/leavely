import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:vacationy/providers/auth_provider.dart';
import 'package:vacationy/providers/locale_provider.dart';
import 'package:vacationy/screens/auth/login_screen.dart';
import 'package:vacationy/screens/user/user_dashboard_screen.dart';
import 'package:vacationy/screens/manager/manager_dashboard_screen.dart';
import 'package:vacationy/screens/admin/admin_dashboard_screen.dart';
import 'package:vacationy/screens/admin/super_admin_dashboard_screen.dart';
import 'package:vacationy/theme/app_theme.dart';
import 'package:vacationy/l10n/app_localizations.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await dotenv.load(fileName: ".env");
  // Database service will initialize lazily on first use
  
  runApp(const VacationyApp());
}

class VacationyApp extends StatelessWidget {
  const VacationyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, localeProvider, child) {
          return MaterialApp(
            title: 'Leavly',
            debugShowCheckedModeBanner: false,
            
            // Theme
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            
            // Localization
            locale: localeProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('fa'),
            ],
            
            // RTL support
            builder: (context, child) {
              return Directionality(
                textDirection: localeProvider.isRTL
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child!,
              );
            },
            
            // Home
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

// Auth Wrapper to determine initial screen based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isInitialLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!authProvider.isAuthenticated) {
          return const LoginScreen();
        }

        if (authProvider.isSuperAdmin) {
          return const SuperAdminDashboardScreen();
        } else if (authProvider.isAdmin) {
          return const AdminDashboardScreen();
        } else if (authProvider.isManager) {
          return const ManagerDashboardScreen();
        } else {
          return const UserDashboardScreen();
        }
      },
    );
  }
}
