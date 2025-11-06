import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'loginscreen.dart'; // Import your login page file

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  _UserProfileState createState() => _UserProfileState();
}

class _UserProfileState extends State<ProfileScreen> {
  Uint8List? _image;
  final picker = ImagePicker();
  String _userName = "";
  String _phoneNumber = "";
  String _email = "";
  bool _imageSaved = false;
  int _selectedIndex = 3; // Index for profile

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Fetch user data
        String? userName = user.displayName;
        // String? phoneNumber = user.phoneNumber;
        String? email = user.email;

        setState(() {
          _userName = userName ?? "";
          // _phoneNumber = phoneNumber ?? "";
          _email = email ?? "";
        });
        await _loadImage(user.uid);
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  Future<void> _loadImage(String userId) async {
    try {
      final Reference ref = FirebaseStorage.instance.ref().child('user_avatars').child('$userId.jpg');
      final Uint8List? imageData = await ref.getData();
      setState(() {
        _image = imageData;
        _imageSaved = true;
      });
    } catch (e) {
      print('Error loading image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFBFA2DB), // Light purple - replace with the lighter color extracted from your image
              Color(0xFF9C82CA), // Dark purple - replace with the darker color extracted from your image
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          children: <Widget>[
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: <Widget>[
                  // Keep the avatar code as is.
                  GestureDetector(
                    onTap: getImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _image != null ? MemoryImage(_image!) : null,
                      child: _image == null ? const Icon(Icons.camera_alt, size: 60, color: Colors.grey) : null,
                    ),
                  ),
                  const SizedBox(height: 45), // Increase spacing
                  // Wrap each detail in a Card
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: ListTile(
                      leading: Icon(Icons.person, color: Colors.deepPurpleAccent),
                      title: Text(_userName, style: TextStyle(color: Colors.black)),
                    ),
                  ),
                  // Card(
                  //   margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  //   child: ListTile(
                  //     leading: Icon(Icons.phone, color: Colors.deepPurpleAccent),
                  //     title: Text(_phoneNumber),
                  //   ),
                  // ),
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: ListTile(
                      leading: Icon(Icons.email, color: Colors.deepPurpleAccent),
                      title: Text(_email),
                    ),
                  ),
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: ListTile(
                      leading: Icon(Icons.library_books, color: Colors.deepPurpleAccent),
                      title: Text('Library'),
                      onTap: _navigateToLibrary, // Navigate to library screen
                    ),
                  ),
                  Card(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: ListTile(
                      leading: Icon(Icons.logout, color: Colors.deepPurpleAccent),
                      title: Text('Logout'),
                      onTap: _logout,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tag),
            label: 'Browse',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurpleAccent,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
      ),
    );
  }

  Future<void> getImage() async {
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _image = bytes;
        _imageSaved = false; // Reset _imageSaved when a new image is selected
      });
      await _saveImageToDatabase(_image!);
    } else {
      print('No image selected.');
    }
  }

  Future<void> _saveImageToDatabase(Uint8List image) async {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final User? user = auth.currentUser;
    if (user != null) {
      final Reference storageRef = FirebaseStorage.instance.ref().child('user_avatars').child('${user.uid}.jpg');
      final UploadTask uploadTask = storageRef.putData(image);
      await uploadTask.whenComplete(() async {
        setState(() {
          _imageSaved = true; // Set _imageSaved to true after image is saved
        });
      });
    }
  }

  Future<void> _navigateToLibrary() async {
    Navigator.pushNamed(context, '../screens/hot_mangas'); // Navigate to library screen
  }

  Future<void> _logout() async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()), // Navigate to your login page
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Handle navigation based on the selected index
      switch (index) {
        case 0:
        // Navigate to home screen
          Navigator.pushNamed(context, '../screens/home');
          break;
        case 1:
        // Navigate to search screen
          Navigator.pushNamed(context, '../screens/search_screen');
          break;
        case 2:
        // Navigate to browse screen
          Navigator.pushNamed(context, '../screens/tags_screen');
          break;
        case 3:
        // Stay on profile screen
          break;
      }
    });
  }
}
