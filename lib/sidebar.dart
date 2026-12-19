import 'package:audio_book_compiler/audiobook_cover_area.dart';
import 'package:flutter/material.dart';

import 'models/cover.dart';
import 'title_area.dart';
import 'metadata_table.dart';

class SidebarArea extends StatelessWidget {
  const SidebarArea({super.key, required this.coverValueNotifier, this.onCoverChanged});

  final ValueNotifier<Cover?> coverValueNotifier;
  final void Function(Future<Cover>? newCover)? onCoverChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10, 15, 10, 15),
      child: Column(
        children: [
          TitleArea(),
          AudiobookCoverArea(coverValueNotifier: coverValueNotifier,),
          Divider(),
          MetadataTable(),
        ],
      ),
    );
  }
}
