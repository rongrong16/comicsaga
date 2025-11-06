import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../dataScraper/manga_scraper.dart';
import '../models/manga.dart';
import '../provider/current_reading_provider.dart';
import 'manga_details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Manga>> getManga;
  final MangaScraper mangaScraper = MangaScraper();
  late String endPoint;
  late String liked;
  int pageIndex = 0;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    endPoint = "https://ww7.manganelo.tv/genre?type=topview";
    liked = "https://ww8.manganelo.tv/genre/?state=ongoing&page=2";
    getManga = mangaScraper.latestManga(endPoint);
  }

  Future<List<Manga>> getMangas(String endPoint) {
    return mangaScraper.latestManga(endPoint);
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;

    setState(() {
      _selectedIndex = index;
    });

    String routeName;
    switch (index) {
      case 0:
        routeName = '../screens/home';
        break;
      case 1:
        routeName = '../screens/search_screen';
        break;
      case 2:
        routeName = '../screens/tags_screen';
        break;
      case 3:
        routeName = '../screens/profile';
        break;
      default:
        return;
    }

    Navigator.pushNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: Size(375, 812));
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(60.h),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: ProfileHeader(),
          ),
        ),
        flexibleSpace: Container(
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
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w), // Added padding to the sides
          child: Column(
            children: [
              SizedBox(height: 20.h), // Spacing from the top
              buildMangaSection('Trending Now', endPoint),
              SizedBox(height: 20.h), // Spacing between sections
              buildMangaSection('Top Rated', liked),
              SizedBox(height: 20.h), // Spacing between sections
              // Continue Reading section
              _buildContinueReadingSection(),
            ],
          ),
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

  Widget buildMangaSection(String title, String endPoint) {
    const double sectionHeight = 200;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
              color: Colors.black,
            ),
          ),
        ),
        FutureBuilder(
          future: getMangas(endPoint),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else {
              final mangas = snapshot.data as List<Manga>;
              return Container(
                height: sectionHeight.h,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: mangas.length,
                  itemBuilder: (context, index) {
                    return buildMangaItem(mangas[index]);
                  },
                ),
              );
            }
          },
        ),
      ],
    );
  }

  Widget buildMangaItem(Manga manga) {
    const double imageHeight = 150;
    const double imageWidth = 100;
    const double titleHeight = 40;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MangaDetails(
              imageUrl: manga.coverImageUrl!,
              title: manga.title!,
              mangaLink: manga.mangaLink!,
            ),
          ),
        );
      },
      child: Container(
        width: imageWidth.w,
        margin: EdgeInsets.only(right: 10.w),
        child: Column(
          children: [
            Container(
              height: imageHeight.h,
              width: imageWidth.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: NetworkImage(manga.coverImageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 5.h),
            Container(
              height: titleHeight.h,
              child: Text(
                manga.title!,
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueReadingSection() {
    return Consumer<CurrentReadingProvider>(
      builder: (context, currentReadingProvider, child) {
        List<Manga> currentReadingList = currentReadingProvider.currentReadingList;

        if (currentReadingList.isEmpty) {
          return SizedBox.shrink(); // Hide section if current reading list is empty
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Text(
                'Continue Reading',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20.sp,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              height: 200.h, // Adjust height as needed
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: currentReadingList.length,
                itemBuilder: (context, index) {
                  return _buildContinueReadingItem(currentReadingList[index]);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContinueReadingItem(Manga manga) {
    return Container(
      width: 140.w,
      margin: EdgeInsets.only(right: 10.w),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MangaDetails(
                  imageUrl: manga.coverImageUrl!,
                  title: manga.title!,
                  mangaLink: manga.mangaLink!,
                ),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12.0),
                  ),
                  child: Image.network(
                    manga.coverImageUrl!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  manga.title!,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class ProfileHeader extends StatefulWidget {
  const ProfileHeader({Key? key}) : super(key: key);

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  final TextEditingController _searchController = TextEditingController();
  bool _isDarkMode = false;
  Uint8List? _image;
  String? _displayName; // Added display name variable

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final FirebaseAuth auth = FirebaseAuth.instance;
      final User? user = auth.currentUser;
      if (user != null) {
        final Reference ref = FirebaseStorage.instance.ref().child('user_avatars').child('${user.uid}.jpg');
        final Uint8List? imageData = await ref.getData();
        setState(() {
          _image = imageData;
          _displayName = user.displayName; // Set display name
        });
      }
    } catch (e) {
      print('Error loading user avatar: $e');
    }
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
    // Assuming your app uses MaterialApp.builder and you pass the theme data accordingly:
    // You would typically notify listeners here or call a method on your theme provider.
  }

  void _navigateToProfile() {
    Navigator.pushNamed(context, '../screens/profile');
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h), // Reduced vertical padding
        child: Row(
          children: [
            InkWell(
              onTap: _navigateToProfile, // Navigate to profile page
              child: CircleAvatar(
                radius: 30.w, // Reduced radius for the avatar
                backgroundImage: _image != null ? MemoryImage(_image!) as ImageProvider : AssetImage('assets/default_avatar.jpg') as ImageProvider, // Cast to ImageProvider
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, // Use minimum space necessary
                children: [
                  FutureBuilder(
                    future: _fetchDisplayName(), // Fetch the display name asynchronously
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        // Display a loading indicator while fetching the display name
                        return CircularProgressIndicator();
                      } else {
                        if (snapshot.hasData) {
                          // If display name is available, display it
                          return Text(
                            snapshot.data.toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp, // Possibly reduced font size
                            ),
                            overflow: TextOverflow.ellipsis,
                          );
                        } else {
                          // If display name is not available, display 'Guest'
                          return Text(
                            'Guest',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp, // Possibly reduced font size
                            ),
                            overflow: TextOverflow.ellipsis,
                          );
                        }
                      }
                    },
                  ),
                  Text(
                    'Stay trending!',
                    style: TextStyle(
                      fontSize: 12.sp, // Possibly reduced font size
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(isDarkMode ? Icons.wb_sunny : Icons.nightlight_round),
              onPressed: _toggleTheme,
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () {
                // Navigate to the settings screen
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _fetchDisplayName() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Fetch user display name
        String? displayName = user.displayName;
        return displayName;
      }
    } catch (e) {
      print('Error fetching display name: $e');
    }
    return null;
  }
}




