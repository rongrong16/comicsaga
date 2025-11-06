import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../dataScraper/manga_scraper.dart';
import '../models/manga.dart';
import 'manga_details.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final mangaScraper = MangaScraper();
  var endPoint = "https://ww8.manganelo.tv/genre/Manhwa?page=1";
  var userIsSearching = false;
  final TextEditingController _textEditingController = TextEditingController();
  String enteredText = '';
  int _selectedIndex = 1;

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
      // Example: Navigate to HomeScreen
        Navigator.pushReplacementNamed(context, '../screens/home');
        break;
      case 1:
      // SearchScreen is the current screen, so we don't need to navigate
        break;
      case 2:
      // Example: Navigate to TagsScreen
        Navigator.pushReplacementNamed(context, '../screens/tags_screen');
        break;
      case 3:
      // Example: Navigate to ProfileScreen
        Navigator.pushReplacementNamed(context, '../screens/profile');
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context, designSize: Size(360, 690), minTextAdapt: true, splitScreenMode: true);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false, // This removes the back button
        backgroundColor: Colors.transparent, // AppBar background color
        elevation: 0,
        title: Container(
          height: 38.h,
          width: ScreenUtil().setWidth(320), // Adjust the width as needed
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19.h),
            gradient: LinearGradient( // Apply the gradient here
              colors: [
                Color(0xFFBFA2DB), // Light purple
                Color(0xFF9C82CA), // Dark purple
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: TextField(
            controller: _textEditingController,
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: 'Search...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
              prefixIcon: Icon(Icons.search, color: Colors.white),
              border: InputBorder.none,
            ),
            style: TextStyle(color: Colors.white),
            onChanged: (text) {
              setState(() {
                enteredText = text;
              });
            },
            onSubmitted: (text) {
              setState(() {
                enteredText = text;
                endPoint = "https://ww6.manganelo.tv/search/$text";
                userIsSearching = true;
              });
            },
          ),
        ),
        // elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
        child: FutureBuilder<List<Manga>>(
          future: userIsSearching ? mangaScraper.fetchSearchList(endPoint) : mangaScraper.latestManga(endPoint),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No results found.'));
            } else {
              List<Manga> mangas = snapshot.data!;
              return AnimationLimiter(
                child: GridView.builder(
                  padding: EdgeInsets.only(top: 10.h),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: (100 / 180),
                    crossAxisSpacing: 10.w,
                    mainAxisSpacing: 10.h,
                  ),
                  itemCount: mangas.length,
                  itemBuilder: (context, index) {
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      columnCount: 3,
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MangaDetails(
                                    imageUrl: mangas[index].coverImageUrl ?? '',
                                    title: mangas[index].title ?? 'Untitled',
                                    mangaLink: mangas[index].mangaLink ?? '',
                                  ),
                                ),
                              );
                            },
                            child: Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      image: DecorationImage(
                                        image: NetworkImage(mangas[index].coverImageUrl ?? ''),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 5.h),
                                Text(
                                  mangas[index].title ?? 'Untitled',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.sp,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }
          },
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
}
