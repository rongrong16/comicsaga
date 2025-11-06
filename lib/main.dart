import 'dart:async';
import 'package:comic_saga/provider/current_reading_provider.dart';
import 'package:comic_saga/provider/favorite_provider.dart';
import 'package:comic_saga/provider/finished_manga_provider.dart';
import 'package:comic_saga/provider/watch_later.dart';
import 'package:comic_saga/screens/home_screen.dart';
import 'package:comic_saga/screens/hot_mangas.dart';
import 'package:comic_saga/screens/loginscreen.dart';
import 'package:comic_saga/screens/profile.dart';
import 'package:comic_saga/screens/search_screen.dart';
import 'package:comic_saga/screens/tags_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart'; // Import the LoginScreen from the correct file

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<WatchLaterProvider>(
          create: (context) => WatchLaterProvider(),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (context) => FavoriteProvider(),
        ),
        ChangeNotifierProvider<FinishedProvider>(
          create: (context) => FinishedProvider(),
        ),
        ChangeNotifierProvider<CurrentReadingProvider>(
          create: (context) => CurrentReadingProvider(),
        ),
      ],
      child: MangaGo(),
    ),
  );
}

class MangaGo extends StatelessWidget {
  const MangaGo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Splash Screen Example',
      home: SplashScreen(),
      routes: {
        '../screens/home': (context) => HomeScreen(), // Replace with your actual Home screen
        '../screens/search_screen': (context) => SearchScreen(), // Replace with your actual Search screen
        '../screens/hot_mangas': (context) => FavoriteMangaPage(), // Replace with your actual Library screen
        '../screens/tags_screen': (context) => TagsScreen(), // Replace with your actual Tags screen
        '../screens/profile': (context) => ProfileScreen(),
        // '/profile': (context) => ProfileScreen(), // Replace with your actual Profile screen
      },
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LoginScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF614385), // Purple color #614385
      body: Center(
        child: Image.asset(
          'assets/images/logo.png', // Corrected the path to match the pubspec.yaml
          width: 200, // Adjust width as needed
          height: 200, // Adjust height as needed
        ),
      ),
    );
  }
}

