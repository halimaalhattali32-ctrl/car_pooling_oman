
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Screens
import 'screens/auth/welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/rides/offer_ride_screen.dart';
import 'screens/rides/my_bookings_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase (if you're using it)
  await Supabase.initialize(
    url: 'https://uqnzeigkgspgwvahdgbr.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVxbnplaWdrZ3NwZ3d2YWhkZ2JyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU2Mzk2NzgsImV4cCI6MjA5MTIxNTY3OH0.kB2lijBbBULSc63Pl8xxJXaZY-iV4NTfb0nTHuXwAcw',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // ✅ THIS is what controls first page
      initialRoute: '/welcome',

      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home': (context) => const HomeScreen(),
        '/offer': (context) => const OfferRideScreen(),
        '/bookings': (context) => const MyBookingsScreen(),
        
      },
    );
  }
}