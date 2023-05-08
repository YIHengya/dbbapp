import 'package:flutter/material.dart';
class DraggableImages extends StatelessWidget {
  final List<String> imageUrls;
  const DraggableImages({super.key, required this.imageUrls});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: imageUrls.asMap().entries.map((entry) {
        final int index = entry.key;
        final String url = entry.value;
        return DraggableImage(imageUrl: url, top: 10 + index * 100.0, left: 10);
      }).toList(),
    );
  }
}

class DraggableImage extends StatefulWidget {
  final String imageUrl;
  final double top;
  final double left;

  const DraggableImage({super.key, required this.imageUrl, required this.top, required this.left});
  @override
  State<DraggableImage> createState() => _DraggableImageState();
}

class _DraggableImageState extends State<DraggableImage> {
  Offset _offset = Offset.zero;
  bool _dragging = false;

  @override void initState() {
    super.initState();
    _offset = Offset(widget.left, widget.top);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
        left: _offset.dx,
        top: _offset.dy,
        child: GestureDetector(
            onPanDown: (details) {
              setState(() {
                _dragging = true;
              });
            },
            onPanUpdate: (details) {
              setState(() {
                _offset += details.delta;
              });
            },
            onPanEnd: (details) {
              setState(() {
                _dragging = false;
              });
            },
            child: Image.network(
              widget.imageUrl,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              height: 100,
            )
        )
    );
  }
}

