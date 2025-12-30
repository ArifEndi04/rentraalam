import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth_screen.dart';
import 'core/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: Constants.supabaseUrl, anonKey: Constants.supabaseKey);
  runApp(const OutdoorApp());
}

class OutdoorApp extends StatelessWidget {
  const OutdoorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
        colorSchemeSeed: Colors.black,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
      home: const AuthScreen(),
    );
  }
}