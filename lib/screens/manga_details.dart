import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:comic_saga/screens/read_page.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../dataScraper/manga_scraper.dart';
import '../models/manga.dart';
import '../provider/watch_later.dart';
import 'package:provider/provider.dart';
import '../widgets/app_button.dart';
import '../widgets/upload_dialogue.dart';

class MangaDetails extends StatefulWidget {
  final String imageUrl;
  final String mangaLink;
  final String title;
  const MangaDetails(
      {Key? key,
        required this.mangaLink,
        required this.title,
        required this.imageUrl})
      : super(key: key);

  @override
  State<MangaDetails> createState() => _MangaDetailsState();
}

class Comment {
  final String commenterName;
  final String commentContent;
  final DateTime timestamp;

  Comment({
    required this.commenterName,
    required this.commentContent,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'commenterName': commenterName,
      'commentContent': commentContent,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      commenterName: json['commenterName'],
      commentContent: json['commentContent'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class _MangaDetailsState extends State<MangaDetails> {
  MangaScraper mangaScraper = MangaScraper();
  late Future<Manga> getManga;
  bool ascendingOrder = true;
  final TextEditingController commentController = TextEditingController();
  late List<Comment> comments; // Add this line to declare the comments list

  void changeOrder(bool order) {
    setState(() {
      ascendingOrder = order;
    });
  }

  bool permissionGranted = false;

  @override
  void initState() {
    getManga = mangaScraper.fetchMangaInfo(widget.mangaLink);
    comments = []; // Initialize the comments list
    super.initState();
    _getStoragePermission();
    loadComments(); // Load comments when the widget initializes
  }


  Future _getStoragePermission() async {
    final permission = await Permission.storage.request().isGranted;
    if (permission) {
      setState(() {
        permissionGranted = true;
      });
    } else if (await Permission.storage.request().isPermanentlyDenied) {
      await openAppSettings();
    } else if (await Permission.storage.request().isDenied) {
      setState(() {
        permissionGranted = false;
      });
    }
  }

  Future<void> requestStoragePermission() async {
    final status = await Permission.storage.request();
    if (status.isGranted) {
      setState(() {
        permissionGranted = true;
      });
    } else {
      log("the permission is denied");
    }
  }

  Future<void> downloadAndSaveChapters(
      String mangaTitle,
      String chapterTitle,
      List<String> chapterImages,
      ) async {
    final directory = await getApplicationDocumentsDirectory();
    final mangaDirectory = Directory('${directory.path}/$mangaTitle/$chapterTitle');
    await mangaDirectory.create(recursive: true);

    for (int i = 0; i < chapterImages.length; i++) {
      final request = await HttpClient().getUrl(Uri.parse(chapterImages[i]));
      final response = await request.close();

      if (response.statusCode == HttpStatus.ok) {
        final Uint8List bytes = await consolidateHttpClientResponseBytes(response);

        final file = File('${mangaDirectory.path}/image_$i.jpg');
        await file.writeAsBytes(bytes);
      } else {
        log("images can't be downloaded");
      }
    }
  }

// Load comments from SharedPreferences
  Future<void> loadComments() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? commentsJson = prefs.getStringList(widget.mangaLink);
    if (commentsJson != null) {
      setState(() {
        comments = commentsJson.map((json) => Comment.fromJson(jsonDecode(json))).toList();
      });
    }
  }

  // Save comment to SharedPreferences
  Future<void> saveComment() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> commentsJson = comments.map((comment) => jsonEncode(comment.toJson())).toList();
    prefs.setStringList(widget.mangaLink, commentsJson);
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFF9C82CA),
      body: SafeArea(
        child: SizedBox(
          height: double.maxFinite,
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: FutureBuilder(
              future: getManga,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  log(snapshot.error.toString());
                  return Text('Error: ${snapshot.error} gjsljdg');
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                final manga = snapshot.data!;
                return Stack(
                  children: [
                    Container(
                      height: size.height / 2.5,
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F9F9),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(25.r),
                          bottomRight: Radius.circular(25.r),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 10, right: 10, top: 15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Container(
                              height: 30,
                              width: 30,
                              decoration: BoxDecoration(
                                  border: Border.all(
                                    width: 1,
                                    color: Colors.black,
                                  ),
                                  borderRadius: BorderRadius.circular(10.r)),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 10.h,
                          ),
                          Row(
                            children: [
                              Container(
                                height: 200,
                                width: 130,
                                decoration: BoxDecoration(
                                    image: DecorationImage(
                                        image: NetworkImage(widget.imageUrl),
                                        fit: BoxFit.cover),
                                    border: Border.all(
                                        width: 2, color: Colors.white),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: const [
                                      BoxShadow(
                                        blurRadius: 5,
                                        spreadRadius: 0.2,
                                        color: Colors.black,
                                        offset: Offset(0, 0),
                                      )
                                    ]),
                              ),
                              SizedBox(
                                width: 10.w,
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: size.width * 0.54,
                                    child: Text(
                                      widget.title,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18.sp),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 3,
                                    ),
                                  ),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  Text(manga.dateOfUpdate!),
                                  SizedBox(
                                    height: 10.h,
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: 'Status: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black),
                                        ),
                                        TextSpan(
                                            text: '${manga.status} ',
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: 'Author: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black),
                                        ),
                                        TextSpan(
                                            text: '${manga.author} ',
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: 'Views: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black),
                                        ),
                                        TextSpan(
                                            text: '${manga.views} ',
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: 'Rating: ',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black),
                                        ),
                                        TextSpan(
                                            text: '${manga.rating} ',
                                            style: const TextStyle(
                                                color: Colors.black)),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                ],
                              )
                            ],
                          ),
                          SizedBox(
                            height: 9.h,
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.0,
                              vertical: 20.0, // Adjust the vertical padding to leave space at the bottom
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(40),
                              border: Border.all(color: Colors.black, width: 1),
                            ),
                            width: double.maxFinite,
                            height: 500,
                            child: ContainedTabBarView(
                              tabs: const [
                                Text(
                                  'Story',
                                  style: TextStyle(color: Colors.black),
                                ),
                                Text(
                                  'Chapters',
                                  style: TextStyle(color: Colors.black),
                                ),
                                Text(
                                  'Comments',
                                  style: TextStyle(color: Colors.black),
                                ),
                              ],
                              views: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 15, right: 10, left: 10),
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Genres :",
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10.h,
                                        ),
                                        SizedBox(
                                          width: double.maxFinite,
                                          child: Text(
                                            manga.genres!.join(' \u2022 '),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 30.h,
                                        ),
                                        RichText(
                                          textAlign: TextAlign.justify,
                                          text: TextSpan(
                                            children: [
                                              TextSpan(
                                                text: 'Alternative: ',
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black,
                                                ),
                                              ),
                                              TextSpan(
                                                text: '\n\n ${manga.alternative} ',
                                                style: const TextStyle(
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 20.h,
                                        ),
                                        Text(
                                          "Description :",
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10.h,
                                        ),
                                        Text(
                                          manga.story!.substring(40, manga.story!.length),
                                          style: TextStyle(fontSize: 12.sp),
                                          textAlign: TextAlign.justify,
                                        ),
                                        SizedBox(
                                          height: 20.h,
                                        ),
                                        Text(
                                          "Options :",
                                          style: TextStyle(
                                              color: Colors.black,
                                              fontSize: 20.sp,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10.h,
                                        ),
                                        Row(
                                          children: [
                                            Consumer<WatchLaterProvider>(
                                              builder: (context,
                                                  watchLaterProvider, child) {
                                                return AppButton(
                                                  onTap: () {
                                                    log("manga info:$manga");
                                                    if (manga
                                                        .isAddedToWatchLater ==
                                                        false) {
                                                      // log(manga.title!);
                                                      // log(manga.coverImageUrl!);
                                                      watchLaterProvider
                                                          .addToWatchLater(
                                                          Manga(
                                                            mangaLink:
                                                            widget.mangaLink,
                                                            title: widget.title,
                                                            coverImageUrl:
                                                            widget.imageUrl,
                                                          ));
                                                    } else {
                                                      watchLaterProvider
                                                          .removeFromWatchLater(
                                                          manga);
                                                    }
                                                    if (manga
                                                        .isAddedToWatchLater ==
                                                        true) {
                                                      manga.isAddedToWatchLater =
                                                      false;
                                                    } else {
                                                      manga.isAddedToWatchLater =
                                                      true;
                                                    }
                                                    log(manga
                                                        .isAddedToWatchLater
                                                        .toString());
                                                  },
                                                  color: Color(0xFF9C82CA),
                                                  buttontext: manga
                                                      .isAddedToWatchLater ==
                                                      false
                                                      ? "Read Later"
                                                      : "Remove from Read later",

                                                  width: 150.w,
                                                  textStyle: TextStyle(color: Colors.white),
                                                );
                                              },
                                            ),
                                            SizedBox(
                                              width: 20.w,
                                            ),
                                            AppButton(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  PageRouteBuilder(
                                                    pageBuilder: (context,
                                                        animation,
                                                        secondaryAnimation) {
                                                      return FadeTransition(
                                                        opacity: animation,
                                                        child: ReadPage(
                                                          chapterTitle:
                                                          "${manga.chaptersMap![manga.chaptersMap!.length - 1]['title']}",
                                                          mangaLink:
                                                          "${manga.chaptersMap![manga.chaptersMap!.length - 1]['chapterLink']}",
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                              color: Color(0xFF9C82CA),
                                              buttontext: "Start Reading",
                                              width: 150.w,
                                              textStyle: TextStyle(color: Colors.white),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 10.h,
                                        ),
                                        Center(
                                          child: AppButton(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (BuildContext context) {
                                                  return UploadDialog(
                                                    manga: Manga(
                                                      isAddedToFavorite: manga.isAddedToFavorite,
                                                      isAddedToCurrentRead: manga.isAddedToCurrentRead,
                                                      isAddedToFinished: manga.isAddedToFinished,
                                                      isAddedToWatchLater: manga.isAddedToWatchLater,
                                                      mangaLink: widget.mangaLink,
                                                      title: widget.title,
                                                      coverImageUrl: widget.imageUrl,
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            buttontext: "Add",
                                            color: Color(0xFF9C82CA),
                                            width: 150,
                                            textStyle: TextStyle(color: Colors.white),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SizedBox(
                                      child: Padding(
                                          padding: EdgeInsets.only(right: 20.w),
                                          child: InkWell(
                                            onTap: () {
                                              showOrderPopupMenu(context);
                                            },
                                            child: const Icon(
                                                Icons.more_horiz,
                                                color: Colors.black
                                            ),
                                          )),
                                    ),
                                    Expanded(
                                      child: ListView.builder(
                                        itemCount: manga.chaptersMap!.length,
                                        itemBuilder:
                                            (BuildContext context, int index) {
                                          final chapter = ascendingOrder
                                              ? manga.chaptersMap![index]
                                              : manga.chaptersMap![
                                          manga.chaptersMap!.length -
                                              index -
                                              1];
                                          if (chapter.isNotEmpty) {
                                            return InkWell(
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  PageRouteBuilder(
                                                    pageBuilder: (context,
                                                        animation,
                                                        secondaryAnimation) {
                                                      return FadeTransition(
                                                        opacity: animation,
                                                        child: ReadPage(
                                                          chapterTitle:
                                                          "${chapter['title']}",
                                                          mangaLink:
                                                          "${chapter['chapterLink']}",
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                              child: ListTile(
                                                title: SizedBox(
                                                  width: double.maxFinite,
                                                  child: Text(
                                                    """${chapter["chapterName"]}""",
                                                    style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontWeight:
                                                        FontWeight.bold),
                                                    overflow:
                                                    TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                subtitle: Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                                  children: [
                                                    Text(
                                                        """Views: ${chapter["views"]}"""),
                                                    Text(
                                                        """${chapter["uploadDate"]}"""),
                                                  ],
                                                ),
                                                trailing: InkWell(
                                                    onTap: () {
                                                      if (permissionGranted) {
                                                        downloadAndSaveChapters(
                                                            widget.title,
                                                            """${chapter["chapterName"]}""",
                                                            [
                                                              "https://cm.blazefast.co/1d/57/1d5799b2d06f4b91c5e245cd8b0aee0b.jpg",
                                                              "https://cm.blazefast.co/cf/4f/cf4fb340afc1ae8375ff7b5798dd1abb.jpg",
                                                              "https://cm.blazefast.co/ed/42/ed42d066ee78bceef49d6c4be47b02cc.jpg"
                                                            ]);
                                                      } else {
                                                        requestStoragePermission();
                                                      }
                                                    },
                                                    child: const Icon(
                                                        Icons.download)),
                                              ),
                                            );
                                          } else {
                                            return Container();
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                // Inside your Comments section in the UI
                                // Inside your Comments section in the UI
                                Container(
                                  color: Colors.white,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      const SizedBox(height: 20),
                                      const Text(
                                        'Comments',
                                        style: TextStyle(color: Colors.black, fontSize: 18),
                                      ),
                                      const SizedBox(height: 10),
                                      Expanded(
                                        child: ListView.builder(
                                          itemCount: comments.length,
                                          itemBuilder: (BuildContext context, int index) {
                                            final Comment comment = comments[index];
                                            return ListTile(
                                              title: Text(comment.commenterName),
                                              subtitle: Text(comment.commentContent),
                                            );
                                          },
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: TextField(
                                                controller: commentController,
                                                decoration: const InputDecoration(
                                                  hintText: 'Add a comment...',
                                                  border: OutlineInputBorder(),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            IconButton(
                                              icon: const Icon(Icons.send),
                                              onPressed: () {
                                                final newComment = Comment(
                                                  commenterName: 'User', // You can replace 'User' with the actual user's name
                                                  commentContent: commentController.text,
                                                  timestamp: DateTime.now(),
                                                );
                                                setState(() {
                                                  comments.add(newComment);
                                                  commentController.clear();
                                                });
                                                saveComment(); // Save the new comment
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              onChange: (index) => log(index.toString()),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }


  void showOrderPopupMenu(BuildContext context) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final Offset offset = button.localToGlobal(Offset(0.0, button.size.height));

    showMenu(
      context: context,
      position:
      RelativeRect.fromLTRB(offset.dx, offset.dy, offset.dx, offset.dy),
      items: [
        const PopupMenuItem<bool>(
          value: true,
          child: Text('Newest First'),
        ),
        const PopupMenuItem<bool>(
          value: false,
          child: Text('Oldest First'),
        ),
      ],
    ).then((value) {
      if (value != null) {
        changeOrder(value);
      }
    });
  }
}
