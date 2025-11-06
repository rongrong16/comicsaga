import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../dataScraper/manga_scraper.dart';
import 'manga_list.dart';

class TagsScreen extends StatefulWidget {
  const TagsScreen({Key? key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  late Future<List<String>> tagsFuture;
  final MangaScraper mangaScraper = MangaScraper();
  int _selectedIndex = 2;

  @override
  void initState() {
    tagsFuture = mangaScraper.fetchTags();
    super.initState();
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
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8e44ad), // Purple color
              Colors.white,
              Color(0xFF614385), // Your specified color
            ],
            stops: [0.0, 0.5, 1.0], // Adjust stops to cover full height
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),
              _buildBox("Sorting Options:", _buildSortingOptions()),
              SizedBox(height: 20.h),
              _buildBox("Status of Manga:", _buildMangaStatusOptions()),
              SizedBox(height: 20.h),
              _buildBox("Genre:", _buildTagList()),
              SizedBox(height: 20.h),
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

  Widget _buildBox(String title, Widget content) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.transparent, // Set background color to transparent
        borderRadius: BorderRadius.circular(10.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            spreadRadius: 2,
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10.h),
          content,
        ],
      ),
    );
  }


  Widget _buildSortingOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 10),
        Expanded(
          child: _buildSortingOptionBox("Latest", "https://ww6.manganelo.tv/genre/Mature?page="),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _buildSortingOptionBox("Newest", "https://ww6.manganelo.tv/genre/Mature?type=newest&page="),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _buildSortingOptionBox("Top View", "https://ww6.manganelo.tv/genre/Mature?type=topview&page="),
        ),
        SizedBox(width: 10),
      ],
    );
  }

  Widget _buildMangaStatusOptions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 10),
        Expanded(
          child: _buildStatusOptionBox("All", "https://ww6.manganelo.tv/genre/Mature?page="),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _buildStatusOptionBox("Completed", "https://ww6.manganelo.tv/genre/Mature?state=completed&page="),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _buildStatusOptionBox("OnGoing", "https://ww6.manganelo.tv/genre/Mature?state=ongoing&page="),
        ),
        SizedBox(width: 10),
      ],
    );
  }

  Widget _buildOptionContainer(List<Widget> children) {
    return Column(
      children: children,
    );
  }

  Widget _buildSortingOptionBox(String title, String endPoint) {
    return InkWell(
      onTap: () {
        _navigateToMangaList(title, endPoint);
      },
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center( // Centering the text
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusOptionBox(String title, String endPoint) {
    return InkWell(
      onTap: () {
        _navigateToMangaList(title, endPoint);
      },
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.0),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Center( // Centering the text
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildTagList() {
    return FutureBuilder(
      future: tagsFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          log(snapshot.error.toString());
          return Text('Error: ${snapshot.error} gjsljdg');
        } else if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: Colors.redAccent,
            ),
          );
        } else {
          final mangas = snapshot.data!;
          return SizedBox(
            height: MediaQuery.of(context).size.height,
            width: double.maxFinite,
            child: AnimationLimiter(
              child: GridView.count(
                physics: NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                childAspectRatio: (80 / 30),
                crossAxisSpacing: 10.0,
                mainAxisSpacing: 10.0,
                children: List.generate(
                  mangas.length,
                      (int index) {
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      columnCount: 3,
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.5),
                                  spreadRadius: 2,
                                  blurRadius: 5,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Center(
                              child: InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation, secondaryAnimation) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: MangaList(
                                            title: mangas[index],
                                            endPoint: "https://ww6.manganelo.tv/genre/${mangas[index]}?page=",
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                                child: Text(
                                  mangas[index],
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        }
      },
    );
  }

  void _navigateToMangaList(String title, String endPoint) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: MangaList(
              title: title,
              endPoint: endPoint,
            ),
          );
        },
      ),
    );
  }
}