import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:omra_track/providers/auth_provider.dart';
import 'package:omra_track/providers/location_provider.dart';
import 'package:omra_track/providers/group_provider.dart';
import 'package:omra_track/providers/language_provider.dart';
import 'package:omra_track/providers/health_provider.dart';
import 'package:omra_track/providers/medication_provider.dart';
import 'package:omra_track/providers/prayer_provider.dart';
import 'package:omra_track/providers/voice_assistant_provider.dart';
import 'package:omra_track/screens/splash_screen.dart';
import 'package:omra_track/screens/home_screen_new.dart';
import 'package:omra_track/screens/login_screen.dart';
import 'package:omra_track/screens/map_screen.dart';
import 'package:omra_track/screens/contacts_screen.dart';
import 'package:omra_track/screens/admin_screen.dart';
import 'package:omra_track/services/localization_service.dart';
import 'package:omra_track/utils/app_theme.dart';
import 'package:omra_track/utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => LocationProvider()
            ..initializeGpsTraceService(Constants.gpsTraceAccessToken),
        ),
        ChangeNotifierProvider(create: (_) => GroupProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
        ChangeNotifierProvider(create: (_) => PrayerProvider()),
        ChangeNotifierProvider(create: (_) => VoiceAssistantProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'Omra Track',
            theme: AppTheme.lightTheme.copyWith(
              // Add Arabic font support
              textTheme: AppTheme.lightTheme.textTheme.apply(
                fontFamily: 'NotoKufiArabic',
              ),
            ),
            debugShowCheckedModeBanner: false,
            
            // Localization
            locale: languageProvider.locale,
            supportedLocales: LocalizationService.supportedLocales,
            localizationsDelegates: const [
              LocalizationService.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            
            // RTL support
            builder: (context, child) {
              return Directionality(
                textDirection: languageProvider.isRTL()
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child!,
              );
            },
            
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/home': (context) => const HomeScreenNew(),
              '/login': (context) => const LoginScreen(),
              '/map': (context) => const MapScreen(groupId: 'default'),
              '/contacts': (context) => const ContactsScreen(),
              '/admin': (context) => const AdminScreen(),
            },
          );
        },
      ),
    );
  }
}
