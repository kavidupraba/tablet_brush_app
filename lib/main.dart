import 'package:flutter/material.dart';

void main() => runApp(const DrawingApp());

class DrawingApp extends StatelessWidget {
  const DrawingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const DrawingScreen(),
    );
  }
}

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({super.key});

  @override
  _DrawingScreenState createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  List<List<Offset>> paths = [];
  List<Color> colors = [];
  Color selectedColor = Colors.black;

  void _undo() {
    if (paths.isNotEmpty) {
      setState(() {
        paths.removeLast();
        colors.removeLast();
      });
    }
  }

  void _pickColor() async {
    Color? pickedColor = await showDialog<Color>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Pick a color"),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Colors.black,
                  Colors.red,
                  Colors.green,
                  Colors.blue,
                  Colors.orange,
                  Colors.purple,
                  Colors.brown,
                  Colors.grey,
                  Colors.pink,
                  Colors.yellow,
                  Colors.cyan,
                  Colors.teal,
                  Colors.lime,
                  Colors.indigo,
                  Colors.amber,
                ].map((color) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pop(context, color);
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 1),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );

    if (pickedColor != null) {
      setState(() => selectedColor = pickedColor);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tablet Brush App"),
        actions: [
          IconButton(icon: const Icon(Icons.undo), onPressed: _undo),
          IconButton(icon: const Icon(Icons.color_lens), onPressed: _pickColor),
        ],
      ),
      body: GestureDetector(
        onPanStart: (details) {
          setState(() {
            paths.add([details.localPosition]);
            colors.add(selectedColor);
          });
        },
        onPanUpdate: (details) {
          setState(() {
            paths.last.add(details.localPosition);
          });
        },
        child: CustomPaint(
          painter: DrawingPainter(paths, colors),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class DrawingPainter extends CustomPainter {
  final List<List<Offset>> paths;
  final List<Color> colors;

  DrawingPainter(this.paths, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < paths.length; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round;
      for (int j = 0; j < paths[i].length - 1; j++) {
        canvas.drawLine(paths[i][j], paths[i][j + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}