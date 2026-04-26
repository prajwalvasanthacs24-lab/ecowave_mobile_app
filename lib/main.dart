import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme/app_theme.dart';
import 'app.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/products/providers/product_provider.dart';
import 'features/eco_impact/providers/eco_provider.dart';
import 'features/checkout/providers/checkout_provider.dart';
import 'features/chat/providers/chat_provider.dart';
import 'features/ratings/providers/rating_provider.dart';
import 'features/notifications/providers/notification_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://whxabcdtoerqqxjrtwtg.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndoeGFiY2R0b2VycXF4anJ0d3RnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcyMDIwOTMsImV4cCI6MjA5Mjc3ODA5M30.xtKTrHfezCHLB1BgcHecb6_DdVlgIlxL0IJhKIAu904',
  );

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  // Lock to portrait mode
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const Ecowave());
}

/// Ecowave — Sustainable Marketplace
class Ecowave extends StatelessWidget {
  const Ecowave({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => EcoProvider()),
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => RatingProvider()..loadReviews()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'Ecowave',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const EcowaveApp(),
      ),
    );
  }
}
