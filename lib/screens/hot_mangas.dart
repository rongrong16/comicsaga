import 'package:comic_saga/screens/read_later.dart';
import 'package:flutter/material.dart';

import 'already_read_it.dart';
import 'current_reading.dart';
import 'favorite_mangas.dart';


class FavoriteMangaPage extends StatefulWidget {
  FavoriteMangaPage({Key? key}) : super(key: key);
  @override
  _FavoriteMangaPageState createState() => _FavoriteMangaPageState();
}
class _FavoriteMangaPageState extends State<FavoriteMangaPage> {
  final List<String> listText = [
    "Bookmark",
    "Favorite",
    "I already read it",
    "Current reading"
  ];

  final List<Widget> screens = const [
    ReadLater(),
    FavoriteManga(),
    FinishedManga(),
    CurrentReading(),
  ];

  final List<IconData> icons = const [
    Icons.library_books,
    Icons.favorite,
    Icons.check,
    Icons.book,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Library'), // Set your appbar title
        backgroundColor: Color(0xffccbdee), // Set appbar background color
      ),
      backgroundColor: Colors.white,
      body: ListView.builder(
        itemCount: listText.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xffccbdee),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: ListTile(
                leading: Icon(
                  icons[index],
                  color: Colors.black,
                ),
                title: Text(
                  listText[index],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => screens[index],
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
