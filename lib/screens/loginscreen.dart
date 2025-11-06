import 'package:comic_saga/screens/signupscreen.dart';
import 'package:comic_saga/screens/twofactor.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'forgotpassword.dart';
import 'home_screen.dart';
 // Import the ForgotPassword screen

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  int loginAttempts = 3;

  Future<void> _login(BuildContext context) async {
    try {
      String email = _emailController.text.trim();
      String password = _passwordController.text.trim();

      // Check if email and password are not empty
      if (email.isEmpty || password.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email/phone number and password are required.'),
          ),
        );
        return;
      }

      // Check if the input is in email format
      bool isEmail = _isValidEmail(email);

      if (isEmail) {
        // Email login
        // Proceed with email and password authentication
        UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Proceed to the Two-Factor Authentication screen if the user's email is verified
        if (userCredential.user != null && userCredential.user!.emailVerified) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        } else {
          // Send verification code via email
          await _sendVerificationCodeByEmail(email);
          // Navigate to the Two-Factor Authentication screen
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => TwoFactor(phoneNumber: email, verificationId: '',)),
          );
        }
      } else {
        // Phone number login
        // Proceed with phone authentication
        // Initiate phone authentication using Firebase Authentication
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: email,
          verificationCompleted: (PhoneAuthCredential credential) async {
            // Sign in with the completed credential
            await FirebaseAuth.instance.signInWithCredential(credential);
            // Redirect to homepage or any other screen after successful login
            // For now, let's navigate to a hypothetical homepage
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomeScreen()), // Replace HomePage with your actual homepage widget
            );
          },
          verificationFailed: (FirebaseAuthException e) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to verify phone number: ${e.message}'),
              ),
            );
          },
          codeSent: (String verificationId, int? resendToken) async {
            // Navigate to the Two-Factor Authentication screen after code is sent
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => TwoFactor(verificationId: verificationId, phoneNumber: email,)),
            );
          },
          codeAutoRetrievalTimeout: (String verificationId) {
            // Handle timeout if necessary
          },
        );
      }
    } catch (e) {
      // Handle other errors
      print('Error during login: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error during login: $e'),
        ),
      );
    }
  }

  bool _isValidEmail(String email) {
    // A simple email format validation
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }


  Future<void> _sendVerificationCodeByEmail(String email) async {
    try {
      // Send the verification code to the user's email
      await FirebaseAuth.instance.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: ActionCodeSettings(
          url: 'https://www.example.com', // URL to open the app after email verification
          androidPackageName: 'com.example.sad', // Package name of the app
          androidInstallApp: true,
          handleCodeInApp: true,
        ),
      );
    } catch (e) {
      print('Failed to send verification code to email: $e');
      // Handle error accordingly
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF614385),
      body: SafeArea(
        child: Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 50,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 150,
                  height: 150,
                ),
              ),
              Positioned(
                top: 200,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            child: const Text('Log In'),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.deepPurple,
                              side: const BorderSide(color: Colors.deepPurple),
                              minimumSize: const Size(100, 40),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => SignUpScreen()),
                              );
                            },
                            child: const Text('Sign Up'),
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.deepPurple,
                              minimumSize: const Size(100, 40),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          hintText: 'Enter email/phone number',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: 'Password',
                        ),
                      ),
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            // Navigate to the ForgotPassword screen
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ForgotPassword()),
                            );
                          },
                          child: const Text(
                            'Forgot Password?',
                            style: TextStyle(color: Colors.black),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          _login(context); // Call the login function
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.deepPurple,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('Log In'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}