import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:ecommerce_app/screens/auth_wrapper.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// --- APP COLOR PALETTE (Cool Teal Theme) ---
const Color kRichBlack = Color(0xFF222831);
const Color kPrimary = Color(0xFF00ADB5);
const Color kSecondary = Color(0xFF393E46);
const Color kOffWhite = Color(0xFFEEEEEE);
const Color kSurfaceWhite = Color(0xFFFFFFFF);

// Modern gradient
const LinearGradient kPrimaryGradient = LinearGradient(
  colors: [Color(0xFF00ADB5), Color(0xFF00969C)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

  final cartProvider = CartProvider();
  cartProvider.initializeAuthListener();

  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );

  FlutterNativeSplash.remove();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AURAH SHOP',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPrimary,
          brightness: Brightness.light,
          primary: kPrimary,
          onPrimary: Colors.white,
          secondary: kSecondary,
          background: kOffWhite,
          surface: kSurfaceWhite,
          onSurface: kRichBlack,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: kOffWhite,

        // Cool modern font - Poppins for a sleek look
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme.copyWith(
            displayLarge: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: kRichBlack,
              letterSpacing: -1.0,
            ),
            displayMedium: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: kRichBlack,
              letterSpacing: -0.5,
            ),
            displaySmall: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: kRichBlack,
            ),
            titleLarge: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kRichBlack,
            ),
            bodyLarge: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: kRichBlack,
            ),
            bodyMedium: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: kSecondary,
            ),
            labelLarge: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),

        // --- COOL BUTTON THEME WITH GRADIENTS ---
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 3,
            shadowColor: kPrimary.withOpacity(0.4),
            textStyle: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
        ),

        // --- FLOATING ACTION BUTTON THEME ---
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 4,
          iconSize: 56,
        ),

        // --- COOL TEXT FIELD STYLE ---
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: kSecondary.withOpacity(0.1), width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kPrimary, width: 2.5),
          ),
          labelStyle: GoogleFonts.poppins(
            color: kSecondary.withOpacity(0.7),
            fontWeight: FontWeight.w500,
          ),
          hintStyle: GoogleFonts.poppins(
            color: kSecondary.withOpacity(0.5),
            fontWeight: FontWeight.w400,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          // Cool floating label style
          floatingLabelStyle: GoogleFonts.poppins(
            color: kPrimary,
            fontWeight: FontWeight.w600,
          ),
          // ADD SHOW PASSWORD ICON STYLING
          suffixIconColor: kSecondary.withOpacity(0.6),
        ),

        // --- COOL APPBAR STYLE WITH GRADIENT ---
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: kRichBlack,
          elevation: 1,
          shadowColor: kRichBlack.withOpacity(0.1),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: kRichBlack,
            letterSpacing: -0.5,
          ),
          iconTheme: const IconThemeData(color: kRichBlack, size: 24),
          actionsIconTheme: const IconThemeData(color: kRichBlack, size: 24),
        ),

        // --- COOL BOTTOM NAVIGATION BAR ---
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: kPrimary,
          unselectedItemColor: kSecondary.withOpacity(0.6),
          elevation: 12,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
        ),

        // --- COOL SNACKBAR THEME ---
        snackBarTheme: SnackBarThemeData(
          backgroundColor: kRichBlack,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 6,
          contentTextStyle: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
          actionTextColor: kPrimary,
        ),

        // --- COOL DIVIDER THEME ---
        dividerTheme: DividerThemeData(
          color: kSecondary.withOpacity(0.15),
          thickness: 1,
          space: 1,
        ),

        // --- COOL PROGRESS INDICATOR ---
        progressIndicatorTheme: const ProgressIndicatorThemeData(
          color: kPrimary,
          linearTrackColor: kOffWhite,
          circularTrackColor: kOffWhite,
        ),

        // --- COOL LIST TILE THEME ---
        listTileTheme: ListTileThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          tileColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          titleTextStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: kRichBlack,
          ),
          subtitleTextStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w400,
            color: kSecondary,
          ),
        ),

        // --- COOL CHIP THEME ---
        chipTheme: ChipThemeData(
          backgroundColor: kOffWhite,
          selectedColor: kPrimary,
          secondarySelectedColor: kPrimary,
          disabledColor: kSecondary.withOpacity(0.1),
          labelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: kRichBlack,
          ),
          secondaryLabelStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),

        // --- PAGE TRANSITIONS ---
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

// Reusable Password TextField Component
class PasswordTextField extends StatefulWidget {
  final String labelText;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const PasswordTextField({
    super.key,
    required this.labelText,
    this.controller,
    this.validator,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscurePassword,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.labelText,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () {
            setState(() {
              _obscurePassword = !_obscurePassword;
            });
          },
        ),
      ),
    );
  }
}
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // PASSWORD FIELD HERE
            PasswordTextField(
              labelText: 'Password',
              controller: _passwordController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Login logic
              },
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),
            const SizedBox(height: 16),

            // PASSWORD FIELD HERE
            PasswordTextField(
              labelText: 'Password',
              controller: _passwordController,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // CONFIRM PASSWORD FIELD HERE
            PasswordTextField(
              labelText: 'Confirm Password',
              controller: _confirmPasswordController,
              validator: (value) {
                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Signup logic
              },
              child: const Text('Sign Up'),
            ),
          ],
        ),
      ),
    );
  }
}