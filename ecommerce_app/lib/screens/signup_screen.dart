import 'package:ecommerce_app/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


// 1. Create a StatefulWidget
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() =>  _SignUpScreenState();
}

// 2. This is the State class
class  _SignUpScreenState extends State<SignUpScreen> {

  // 3. Create a GlobalKey for the Form
  final _formKey = GlobalKey<FormState>();

  // 4. Create TextEditingControllers
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  // *** 🔑 NEW STATE VARIABLE FOR PASSWORD VISIBILITY ***
  bool _obscurePassword = true;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 5. Clean up controllers when the widget is removed
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }


  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // This is the same: create the user
      final UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );


      if (userCredential.user != null) {
        // Create a document in a 'users' collection
        await _firestore.collection('users').doc(userCredential.user!.uid).set({
          'email': _emailController.text.trim(),
          'role': 'user', // Set the default role to 'user'
          'createdAt': FieldValue.serverTimestamp(), // For our records
        });
      }


      // AuthWrapper will auto-navigate to HomeScreen upon successful sign-up.

    } on FirebaseAuthException catch (e) {
      // Handle specific sign-up errors
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists for that email.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      print(e);
    }finally {
      if(mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    // A Scaffold provides the basic screen structure
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Up'),
        // NOTE: The AppBar automatically adds a back arrow if the screen
        // was pushed onto the navigation stack (Navigator.push).
        // Tapping it will call Navigator.pop(context) and return to the
        // previous screen (LoginScreen), preserving its state.
      ),
      // SingleChildScrollView prevents the keyboard from causing overflow
      body: SingleChildScrollView(
        child: Padding(
          // Add padding around the form
          padding: const EdgeInsets.all(16.0),
          // The Form widget acts as a container for our fields
          child: Form(
            key: _formKey, // Assign our key to the Form
            // A Column arranges its children vertically
            child: Column(
              // Center the contents of the column
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // The Email Text Field
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email';
                    }
                    return null; // 'null' means the input is valid
                  },
                ),

                const SizedBox(height: 16),

                // The Password Text Field
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: const OutlineInputBorder(),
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

                const SizedBox(height: 20),

                // The Sign Up Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50), // Make it wide
                  ),
                  onPressed: _signUp,
                  child: _isLoading
                      ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  )
                      : const Text('Sign Up'),

                ),

                const SizedBox(height: 10),

                // The "Login" toggle button
                TextButton(
                  onPressed: () {
                    // --- CHANGED LOGIC ---
                    // Instead of pushReplacement, we use pop.
                    // This assumes LoginScreen is directly below SignUpScreen,
                    // which is the common pattern. If LoginScreen has state
                    // (like preserved input), popping back will restore it.
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      // Fallback if this is the first screen (shouldn't happen)
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    }
                  },

                  child: const Text("Already have an account? Login"),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}