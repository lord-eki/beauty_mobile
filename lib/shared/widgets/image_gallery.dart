import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Swipeable photo gallery with a "1/4" counter and page dots.
/// Tap opens a full-screen zoomable viewer (set [zoomable] false for cards,
/// where a tap should open the listing instead).
class ImageGallery extends StatefulWidget {
  const ImageGallery({
    super.key,
    required this.images,
    this.zoomable = true,
    this.placeholderIcon = Icons.image_outlined,
    this.compact = false,
  });

  final List<String> images;
  final bool zoomable;
  final IconData placeholderIcon;

  /// Smaller counter and no page dots (for grid cards).
  final bool compact;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _placeholder(ColorScheme scheme) => Container(
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: Icon(widget.placeholderIcon,
            size: 48, color: scheme.onSurfaceVariant),
      );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final images = widget.images;
    if (images.isEmpty) return _placeholder(scheme);

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) => GestureDetector(
            onTap: widget.zoomable ? () => _zoom(context, images[i]) : null,
            child: CachedNetworkImage(
              imageUrl: images[i],
              fit: BoxFit.cover,
              placeholder: (_, _) => _placeholder(scheme),
              errorWidget: (_, _, _) => _placeholder(scheme),
            ),
          ),
        ),
        // Photo count, e.g. "2/5"
        Positioned(
          top: widget.compact ? 6 : 10,
          right: widget.compact ? 6 : 10,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: widget.compact ? 6 : 8, vertical: widget.compact ? 2 : 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.photo_library_outlined,
                    size: 13, color: Colors.white),
                const SizedBox(width: 4),
                Text('${_index + 1}/${images.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        if (images.length > 1 && !widget.compact)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                images.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _zoom(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                child: Center(child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain)),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}