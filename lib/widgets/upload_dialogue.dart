import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../models/manga.dart';
import '../provider/current_reading_provider.dart';
import '../provider/favorite_provider.dart';
import '../provider/finished_manga_provider.dart';

class UploadDialog extends StatefulWidget {
  final Manga manga;
  const UploadDialog({Key? key, required this.manga}) : super(key: key);

  @override
  State<UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<UploadDialog> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return AlertDialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(12.0),
        ),
      ),
      content: SizedBox(
        height: size.height * 0.3,
        width: size.width * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildListItem(
              context,
              onTap: () {
                log("manga info:${widget.manga}");
                if (widget.manga.isAddedToFavorite == false) {
                  Provider.of<FavoriteProvider>(context, listen: false)
                      .addToFavorite(Manga(
                    title: widget.manga.title,
                    coverImageUrl: widget.manga.coverImageUrl,
                  ));
                } else {
                  log("remove");
                  Provider.of<FavoriteProvider>(context, listen: false)
                      .removeFromeFavorite(widget.manga);
                }
                setState(() {
                  widget.manga.isAddedToFavorite =
                  !widget.manga.isAddedToFavorite!;
                });
                log(widget.manga.isAddedToFavorite.toString());
              },
              title: !widget.manga.isAddedToFavorite!
                  ? "Add to Favorite"
                  : "Remove from Favorite",
            ),
            const Divider(),
            _buildListItem(
              context,
              onTap: () {
                log("manga info:${widget.manga}");
                if (widget.manga.isAddedToCurrentRead == false) {
                  Provider.of<CurrentReadingProvider>(context, listen: false)
                      .addToCurrentReading(Manga(
                    mangaLink: widget.manga.mangaLink,
                    title: widget.manga.title,
                    coverImageUrl: widget.manga.coverImageUrl,
                  ));
                } else {
                  Provider.of<CurrentReadingProvider>(context, listen: false)
                      .removeFromeCurrentReading(widget.manga);
                }
                setState(() {
                  widget.manga.isAddedToCurrentRead =
                  !widget.manga.isAddedToCurrentRead!;
                });
                log(widget.manga.isAddedToCurrentRead.toString());
              },
              title: !widget.manga.isAddedToCurrentRead!
                  ? "Add to Current Read"
                  : "Remove from Current Read",
            ),
            const Divider(),
            _buildListItem(
              context,
              onTap: () {
                log("manga info:${widget.manga}");
                if (widget.manga.isAddedToFinished == false) {
                  Provider.of<FinishedProvider>(context, listen: false)
                      .addToFinishMangas(Manga(
                    title: widget.manga.title,
                    coverImageUrl: widget.manga.coverImageUrl,
                  ));
                } else {
                  Provider.of<FinishedProvider>(context, listen: false)
                      .removeFromeFinishMangas(widget.manga);
                }
                setState(() {
                  widget.manga.isAddedToFinished =
                  !widget.manga.isAddedToFinished!;
                });
                log(widget.manga.isAddedToFinished.toString());
              },
              title: !widget.manga.isAddedToFinished!
                  ? "Add to I Already Read It"
                  : "Remove From I Already Read It",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListItem(BuildContext context,
      {required VoidCallback onTap, required String title}) {
    return ListTile(
      onTap: onTap,
      title: Center(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            color: Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 5.h),
    );
  }
}