import 'package:lumi_home/features/journals/widgets/images/journal_gallery_viewer.dart';
import 'package:material_ui/material_ui.dart';

class JournalImageGallery extends StatelessWidget {
  final List<String> images;
  final double spacing;

  const JournalImageGallery({
    super.key,
    required this.images,
    this.spacing = 4,
  });

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();

    if (images.length == 1) {
      return _buildImage(context, 0, double.infinity, 230);
    }

    if (images.length == 3) {
      return _buildThreeImages(context);
    }

    if (images.length == 4) {
      return _buildFourImages(context);
    }

    if (images.length == 5) {
      return _buildRows(context, [2, 3]);
    }

    if (images.length == 6) {
      return _buildRows(context, [3, 3]);
    }

    if (images.length == 7) {
      return _buildRows(context, [2, 5]);
    }

    if (images.length == 8) {
      return _buildRows(context, [2, 6]);
    }

    return _buildRows(context, [images.length > 2 ? 2 : images.length, if (images.length > 2) images.length - 2]);
  }

  Widget _buildImage(BuildContext context, int index, double width, double height) {
    return GestureDetector(
      onTap: () =>Navigator.push(context, MaterialPageRoute(builder: (_) => JournalGalleryViewer(images: images, initialIndex: index))),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.asset(
          images[index],
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(color: Colors.black12, alignment: Alignment.center, child: const Icon(Icons.broken_image_outlined, size: 25)),
        ),
      ),
    );
  }

  Widget _buildThreeImages(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 0.62;

        return SizedBox(
          height: height,
          child: Row(
            children: [
              Expanded(flex: 2, child: _buildImage(context, 0, double.infinity, height)),
              SizedBox(width: spacing),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: _buildImage(context, 1, double.infinity, double.infinity)),
                    SizedBox(height: spacing),
                    Expanded(child: _buildImage(context, 2, double.infinity, double.infinity)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFourImages(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileSize = (constraints.maxWidth - spacing) / 2;

        return Column(
          children: [
            Row(
              children: [
                _buildImage(context, 0, tileSize, tileSize),
                SizedBox(width: spacing),
                _buildImage(context, 1, tileSize, tileSize),
              ],
            ),
            SizedBox(height: spacing),
            Row(
              children: [
                _buildImage(context, 2, tileSize, tileSize),
                SizedBox(width: spacing),
                _buildImage(context, 3, tileSize, tileSize),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildRows(BuildContext context, List<int> rowCounts) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final children = <Widget>[];
        int imageIndex = 0;

        for (final count in rowCounts) {
          final tileWidth = (constraints.maxWidth - spacing * (count - 1)) / count;
          final tileHeight = count <= 3 ? tileWidth : 100.0;
          final row = <Widget>[];

          for (int i = 0; i < count; i++) {
            row.add(_buildImage(context, imageIndex, tileWidth, tileHeight));

            imageIndex++;

            if (i < count - 1) {
              row.add(SizedBox(width: spacing));
            }
          }

          children.add(Row(children: row));

          if (count != rowCounts.last) {
            children.add(SizedBox(height: spacing));
          }
        }

        return Column(children: children);
      },
    );
  }
}
