import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

class MetadataTable extends StatefulWidget {
  const MetadataTable({super.key});

  @override
  State<MetadataTable> createState() => _MetadataTableState();
}

class _MetadataTableState extends State<MetadataTable> {
  final ScrollController _sc = ScrollController();

  @override
  void dispose() {
    _sc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 300),
      child: MacosScrollbar(
        controller: _sc,
        child: SingleChildScrollView(
          controller: _sc,
          clipBehavior: Clip.antiAlias,
          child: Container(
            //decoration: BoxDecoration(border: Border.all()),
            padding: EdgeInsets.all(8),
            // clipBehavior: Clip.antiAlias,
            child: Table(
              columnWidths: const {
                0: IntrinsicColumnWidth(flex: .5),
                1: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              //border: TableBorder.all(borderRadius: BorderRadius.all(Radius.circular(8))),
              children: [
                TableRow(
                  children: [Text('Title'), MacosTextField.borderless()],
                ),
                TableRow(
                  children: [Text('Author'), MacosTextField.borderless()],
                ),
                TableRow(
                  children: [Text('Genre'), MacosTextField.borderless()],
                ),
                TableRow(
                  children: [Text('Tracks'), MacosTextField.borderless()],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
