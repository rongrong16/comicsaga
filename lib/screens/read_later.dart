import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../provider/watch_later.dart';
import 'manga_details.dart';

class ReadLater extends StatefulWidget {
  const ReadLater({Key? key});

  @override
  State<ReadLater> createState() => _ReadLaterState();
}

class _ReadLaterState extends State<ReadLater> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        height: double.maxFinite,
        width: size.width,
        color: Colors.white, // Changed background color to white
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                SizedBox(
                  height: 20.h,
                ),
                Container(
                  padding: EdgeInsets.all(10.0),
                  width: double.infinity, // Extend from left to right
                  decoration: BoxDecoration(
                    color: Color(0xffccbdee), // Added a box with shadow and color
                    borderRadius: BorderRadius.circular(10.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 7,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.bookmark, color: Colors.black), // Added an icon
                      SizedBox(width: 10),
                      Text(
                        "Read Later",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                          color: Colors.black, // Set text color to white
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 5.h,
                ),
                const Divider(),
                SizedBox(
                  height: size.height * 0.5,
                  width: size.width,
                  child: Consumer<WatchLaterProvider>(
                    builder: (context, watchLaterProvider, child) {
                      final watchLaterList = watchLaterProvider.watchLaterList;
                      return ListView.builder(
                        itemCount: watchLaterList.length,
                        itemBuilder: (context, index) {
                          final manga = watchLaterList[index];
                          return Container(
                            margin: EdgeInsets.symmetric(vertical: 5.0),
                            padding: EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: Colors.grey[200], // Box color for manga item
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => MangaDetails(
                                      mangaLink: manga.mangaLink!,
                                      title: manga.title!,
                                      imageUrl: manga.coverImageUrl!,
                                    ),
                                  ),
                                );
                              },
                              title: Text(
                                manga.title ?? "this is the title",
                                style: TextStyle(
                                  color: Colors.black, // Set text color to black
                                ),
                              ),
                              leading: Container(
                                height: double.maxFinite,
                                width: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(5.r),
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      manga.coverImageUrl ??
                                          "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQMwXlTVgzWwkn4gh0jlSAbp6DEzMIBPxREQub1kSs&s",
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
