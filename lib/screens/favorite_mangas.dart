import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../provider/favorite_provider.dart';
import 'manga_details.dart';

class FavoriteManga extends StatefulWidget {
  const FavoriteManga({Key? key});

  @override
  State<FavoriteManga> createState() => _FavoriteMangaState();
}

class _FavoriteMangaState extends State<FavoriteManga> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        height: double.maxFinite,
        width: size.width,
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(10.0),
                  margin: EdgeInsets.only(bottom: 10.0),
                  decoration: BoxDecoration(
                    color: Color(0xffccbdee),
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
                      Icon(Icons.favorite, color: Colors.black),
                      SizedBox(width: 10),
                      Text(
                        "Favorite Comics",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: Consumer<FavoriteProvider>(
                    builder: (context, favoriteProvider, child) {
                      final favoriteList = favoriteProvider.favoriteList;
                      return ListView.builder(
                        itemCount: favoriteList.length,
                        itemBuilder: (context, index) {
                          final manga = favoriteList[index];
                          return Container(
                            margin: EdgeInsets.symmetric(vertical: 5.0),
                            padding: EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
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
