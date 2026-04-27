import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'src/screens/role_selection_screen.dart';
import 'src/screens/admin_screen.dart';
import 'src/screens/volunteer_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "dummy-key",
          appId: "dummy-app-id",
          messagingSenderId: "dummy-sender-id",
          projectId: "dummy-project-id",
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Google Solution Challenge 2026',
      debugShowCheckedModeBanner: false,
      theme: _buildGoogleTheme(),
      initialRoute: '/',
      routes: {
        '/': (context) => RoleSelectionScreen(),
        '/admin': (context) => AdminScreen(),
        '/volunteer': (context) => VolunteerScreen(),
      },
    );
  }

  /// Builds a strict Material 3 theme using Google's brand colors:
  ///   Primary   → Google Blue   #4285F4
  ///   Secondary → Google Green  #34A853
  ///   Tertiary  → Google Yellow #FBBC04
  ///   Error     → Google Red    #EA4335
  ThemeData _buildGoogleTheme() {
    const googleBlue   = Color(0xFF4285F4);
    const googleGreen  = Color(0xFF34A853);
    const googleYellow = Color(0xFFFBBC04);
    const googleRed    = Color(0xFFEA4335);

    final colorScheme = ColorScheme(
      brightness: Brightness.light,

      // Primary — Google Blue
      primary:          googleBlue,
      onPrimary:        Colors.white,
      primaryContainer: const Color(0xFFD3E3FD),
      onPrimaryContainer: const Color(0xFF041E49),

      // Secondary — Google Green
      secondary:          googleGreen,
      onSecondary:        Colors.white,
      secondaryContainer: const Color(0xFFCEEAD6),
      onSecondaryContainer: const Color(0xFF0D3A1F),

      // Tertiary — Google Yellow
      tertiary:          googleYellow,
      onTertiary:        const Color(0xFF3D2E00),
      tertiaryContainer: const Color(0xFFFFE08A),
      onTertiaryContainer: const Color(0xFF261A00),

      // Error — Google Red
      error:          googleRed,
      onError:        Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),

      // Backgrounds & surfaces
      background:   const Color(0xFFF8F9FA),   // Google's light grey
      onBackground: const Color(0xFF1C1B1F),
      surface:      Colors.white,
      onSurface:    const Color(0xFF1C1B1F),
      surfaceVariant:   const Color(0xFFE7E0EC),
      onSurfaceVariant: const Color(0xFF49454F),
      outline:      const Color(0xFF79747E),
      outlineVariant: const Color(0xFFCAC4D0),

      shadow:       Colors.black,
      scrim:        Colors.black,
      inverseSurface:    const Color(0xFF313033),
      onInverseSurface:  const Color(0xFFF4EFF4),
      inversePrimary:    const Color(0xFFA8C7FA),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // Google Sans is the brand typeface; Roboto is the closest safe fallback
      // that ships with Flutter without extra font assets.
      fontFamily: 'Roboto',

      // AppBar — Google Blue background, white text
      appBarTheme: AppBarTheme(
        backgroundColor: googleBlue,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: const TextStyle(
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: Colors.white,
          letterSpacing: 0.15,
        ),
      ),

      // Elevated buttons — solid Google Blue
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: googleBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          elevation: 2,
          textStyle: const TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),

      // Text buttons — Google Blue tinted
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: googleBlue),
      ),

      // Outlined buttons — Google Blue border
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: googleBlue,
          side: const BorderSide(color: googleBlue),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      // FAB — Google Green accent
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: googleGreen,
        foregroundColor: Colors.white,
      ),

      // Chips — light blue tint
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFD3E3FD),
        labelStyle: const TextStyle(color: Color(0xFF041E49)),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: googleBlue, width: 2),
        ),
        labelStyle: const TextStyle(color: googleBlue),
      ),

      // Cards — clean white with subtle shadow
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),

      // Snackbars
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF313033),
        contentTextStyle: TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

