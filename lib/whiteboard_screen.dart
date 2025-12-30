import 'package:flutter/material.dart';

class WhiteboardScreen extends StatefulWidget {
  const WhiteboardScreen({super.key});

  @override
  State<WhiteboardScreen> createState() => _WhiteboardScreenState();
}

class _WhiteboardScreenState extends State<WhiteboardScreen> {
  // List of strokes to draw
  List<Stroke> _strokes = [];

  // Current stroke being drawn
  Stroke? _currentStroke;

  void _startStroke(DragStartDetails details) {
    setState(() {
      final point = details.localPosition;
      _currentStroke = Stroke(
        points: [point],
        color: Colors.black,
        strokeWidth: 3.0,
      );
      _strokes.add(_currentStroke!);
    });
  }

  void _updateStroke(DragUpdateDetails details) {
    setState(() {
      final point = details.localPosition;
      _currentStroke?.points.add(point);
    });
  }

  void _endStroke(DragEndDetails details) {
    setState(() {
      _currentStroke = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Whiteboard'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: GestureDetector(
        onPanStart: _startStroke,
        onPanUpdate: _updateStroke,
        onPanEnd: _endStroke,
        child: Container(
          color: Colors.white,
          width: double.infinity,
          height: double.infinity,
          child: CustomPaint(painter: WhiteboardPainter(strokes: _strokes)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _strokes.clear();
          });
        },
        child: const Icon(Icons.clear),
      ),
    );
  }
}

class Stroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  Stroke({
    required this.points,
    this.color = Colors.black,
    this.strokeWidth = 3.0,
  });
}

class WhiteboardPainter extends CustomPainter {
  final List<Stroke> strokes;

  WhiteboardPainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;

      paint.color = stroke.color;
      paint.strokeWidth = stroke.strokeWidth;

      Path path = Path();
      path.moveTo(stroke.points.first.dx, stroke.points.first.dy);

      for (int i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant WhiteboardPainter oldDelegate) {
    return true;
  }
}
