import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Gaussian Tree',
      theme: ThemeData.dark(),
      home: AnimatedGaussianTreePage(),
    );
  }
}

class AnimatedGaussianTreePage extends StatefulWidget {
  @override
  _AnimatedGaussianTreePageState createState() => _AnimatedGaussianTreePageState();
}

class _AnimatedGaussianTreePageState extends State<AnimatedGaussianTreePage>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  TreeNode? root;
  TreeNode? draggedNode;
  final TextEditingController _inputController = TextEditingController();
  bool _showInputPanel = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(seconds: 1000), // Very long duration for continuous animation
      vsync: this,
    )..repeat();

    root = SampleTreeBuilder.build();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details, Size canvasSize) {
    final node = _findNodeAt(details.localPosition, canvasSize);
    if (node != null) {
      setState(() {
        draggedNode = node;
        node.dragged = true;
      });
    }
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (draggedNode != null) {
      setState(() {
        draggedNode!.targetX = details.localPosition.dx;
        draggedNode!.targetY = details.localPosition.dy;
      });
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (draggedNode != null) {
      setState(() {
        draggedNode!.dragged = false;
        draggedNode = null;
      });
    }
  }

  void _buildTreeFromValues(String input, Size canvasSize) {
    final values = _parseInput(input);
    if (values.isNotEmpty) {
      setState(() {
        root = TreeBuilder.buildFromValues(values);
        PositionCalculator.calculate(root!, canvasSize.width, canvasSize.height);
      });
    }
  }

  List<int> _parseInput(String input) {
    try {
      return input
          .split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .map((s) => int.parse(s.trim()))
          .toList();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid input. Please enter numbers separated by commas or spaces.')),
      );
      return [];
    }
  }

  void _resetToSampleTree(Size canvasSize) {
    setState(() {
      root = SampleTreeBuilder.build();
      PositionCalculator.calculate(root!, canvasSize.width, canvasSize.height);
      _inputController.clear();
    });
  }

  TreeNode? _findNodeAt(Offset position, Size canvasSize) {
    final gaussianSpread = Configuration.getGaussianSpread(canvasSize);
    return _findNodeRecursive(root, position.dx, position.dy, gaussianSpread);
  }

  TreeNode? _findNodeRecursive(TreeNode? node, double x, double y, double gaussianSpread) {
    if (node == null) return null;
    
    final distance = math.sqrt((x - node.x) * (x - node.x) + (y - node.y) * (y - node.y));
    if (distance <= gaussianSpread) {
      return node;
    }
    
    final leftResult = _findNodeRecursive(node.left, x, y, gaussianSpread);
    if (leftResult != null) return leftResult;
    
    return _findNodeRecursive(node.right, x, y, gaussianSpread);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Animated Gaussian Tree',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 4,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _showInputPanel = !_showInputPanel;
                });
              },
              icon: Icon(
                _showInputPanel ? Icons.close : Icons.add_circle,
                color: Colors.white,
                size: MediaQuery.of(context).size.width < 600 ? 16 : 20,
              ),
              label: Text(
                _showInputPanel ? 'Close' : 'Add Values',
                style: TextStyle(
                  color: Colors.white, 
                  fontWeight: FontWeight.bold,
                  fontSize: MediaQuery.of(context).size.width < 600 ? 12 : 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[600],
                foregroundColor: Colors.white,
                elevation: 2,
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.of(context).size.width < 600 ? 8 : 16, 
                  vertical: 8
                ),
              ),
            ),
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final canvasSize = Size(constraints.maxWidth, 
              constraints.maxHeight - (_showInputPanel ? 200 : 0));
          
          // Recalculate positions when size changes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (root != null) {
              PositionCalculator.calculate(root!, canvasSize.width, canvasSize.height);
            }
          });

          return Column(
            children: [
              if (_showInputPanel) _buildInputPanel(canvasSize),
              Expanded(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  child: GestureDetector(
                    onPanStart: (details) => _onPanStart(details, canvasSize),
                    onPanUpdate: _onPanUpdate,
                    onPanEnd: _onPanEnd,
                    child: CustomPaint(
                      size: canvasSize,
                      painter: GaussianTreePainter(
                        root: root,
                        animation: _animationController,
                        draggedNode: draggedNode,
                        canvasSize: canvasSize,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInputPanel(Size canvasSize) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      margin: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Custom Tree',
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _inputController,
            style: TextStyle(color: Colors.white, fontSize: isSmallScreen ? 14 : 16),
            decoration: InputDecoration(
              hintText: isSmallScreen 
                  ? 'Enter values (e.g., 50, 30, 70)'
                  : 'Enter values separated by commas (e.g., 50, 30, 70, 20, 40, 60, 80)',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: isSmallScreen ? 12 : 14),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.blue, width: 2),
              ),
            ),
            onSubmitted: (value) {
              if (value.isNotEmpty) {
                _buildTreeFromValues(value, canvasSize);
              }
            },
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (_inputController.text.isNotEmpty) {
                    _buildTreeFromValues(_inputController.text, canvasSize);
                  }
                },
                icon: Icon(Icons.build, size: isSmallScreen ? 16 : 20),
                label: Text(
                  'Build Tree',
                  style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 8 : 12,
                    vertical: isSmallScreen ? 4 : 8,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _resetToSampleTree(canvasSize),
                icon: Icon(Icons.refresh, size: isSmallScreen ? 16 : 20),
                label: Text(
                  'Reset Sample',
                  style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 8 : 12,
                    vertical: isSmallScreen ? 4 : 8,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  _inputController.text = TreeBuilder.generateRandomValues();
                },
                icon: Icon(Icons.shuffle, size: isSmallScreen ? 16 : 20),
                label: Text(
                  'Random',
                  style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 8 : 12,
                    vertical: isSmallScreen ? 4 : 8,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Tips: Values will be inserted into a binary search tree. Duplicate values will be ignored.',
            style: TextStyle(
              color: Colors.grey[400], 
              fontSize: isSmallScreen ? 10 : 12
            ),
          ),
        ],
      ),
    );
  }
}

class Configuration {
  static double getGaussianSpread(Size canvasSize) {
    // Scale gaussian spread based on screen size
    final minDimension = math.min(canvasSize.width, canvasSize.height);
    return (minDimension * 0.03).clamp(20.0, 50.0);
  }
  
  static double getSpringStrength() => 0.15;
  static double getDamping() => 0.85;
  static int getFps() => 20;
}

class ColorPalette {
  static final List<Color> colors = [
    Color.fromARGB(180, 255, 100, 100),
    Color.fromARGB(180, 100, 255, 100),
    Color.fromARGB(180, 100, 100, 255),
    Color.fromARGB(180, 255, 255, 100),
    Color.fromARGB(180, 255, 100, 255),
    Color.fromARGB(180, 100, 255, 255),
  ];
}

class TreeNode {
  final int value;
  final Color color;
  final double phase;
  TreeNode? left;
  TreeNode? right;
  
  double baseX = 0;
  double baseY = 0;
  double x = 0;
  double y = 0;
  double targetX = 0;
  double targetY = 0;
  double velocityX = 0;
  double velocityY = 0;
  bool dragged = false;

  TreeNode(this.value, this.color) : phase = math.Random().nextDouble() * 2 * math.pi;
}

class TreeBuilder {
  static TreeNode buildFromValues(List<int> values) {
    if (values.isEmpty) throw ArgumentError('Values list cannot be empty');
    
    TreeNode? root;
    final usedColors = <Color>[];
    
    for (int value in values) {
      root = _insertNode(root, value, usedColors);
    }
    
    return root!;
  }
  
  static TreeNode _insertNode(TreeNode? node, int value, List<Color> usedColors) {
    if (node == null) {
      final color = _getNextColor(usedColors);
      usedColors.add(color);
      return TreeNode(value, color);
    }
    
    if (value < node.value) {
      node.left = _insertNode(node.left, value, usedColors);
    } else if (value > node.value) {
      node.right = _insertNode(node.right, value, usedColors);
    }
    // Ignore duplicate values
    
    return node;
  }
  
  static Color _getNextColor(List<Color> usedColors) {
    // Cycle through the color palette
    final index = usedColors.length % ColorPalette.colors.length;
    return ColorPalette.colors[index];
  }
  
  static String generateRandomValues() {
    final random = math.Random();
    final count = 7 + random.nextInt(8); // 7-14 values
    final values = <int>[];
    
    // Generate unique random values between 1 and 100
    while (values.length < count) {
      final value = 1 + random.nextInt(100);
      if (!values.contains(value)) {
        values.add(value);
      }
    }
    
    return values.join(', ');
  }
}

class SampleTreeBuilder {
  static TreeNode build() {
    final root = TreeNode(50, ColorPalette.colors[0]);
    root.left = TreeNode(30, ColorPalette.colors[1]);
    root.right = TreeNode(70, ColorPalette.colors[1]);
    
    root.left!.left = TreeNode(20, ColorPalette.colors[2]);
    root.left!.right = TreeNode(40, ColorPalette.colors[2]);
    root.right!.left = TreeNode(60, ColorPalette.colors[2]);
    root.right!.right = TreeNode(80, ColorPalette.colors[2]);
    
    root.left!.left!.left = TreeNode(10, ColorPalette.colors[3]);
    root.left!.right!.right = TreeNode(45, ColorPalette.colors[3]);
    root.right!.left!.left = TreeNode(55, ColorPalette.colors[3]);
    root.right!.right!.right = TreeNode(90, ColorPalette.colors[3]);
    
    return root;
  }
}

class PositionCalculator {
  static void calculate(TreeNode root, double width, double height) {
    final levels = <int, List<TreeNode>>{};
    _traverseLevels(root, 0, levels);
    
    // Calculate responsive spacing and positioning
    final topMargin = height * 0.1; // 10% of height for top margin
    final availableHeight = height - topMargin;
    final levelHeight = levels.isNotEmpty 
        ? availableHeight / levels.length 
        : height * 0.15;
    
    levels.forEach((level, nodes) {
      final y = topMargin + level * levelHeight;
      final leftMargin = width * 0.05; // 5% margin on each side
      final availableWidth = width - (leftMargin * 2);
      final spacing = availableWidth / (nodes.length + 1);
      
      for (int i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        node.baseX = leftMargin + spacing * (i + 1);
        node.baseY = y;
        node.targetX = node.x = node.baseX;
        node.targetY = node.y = node.baseY;
      }
    });
  }
  
  static void _traverseLevels(TreeNode? node, int level, Map<int, List<TreeNode>> levels) {
    if (node == null) return;
    
    levels.putIfAbsent(level, () => <TreeNode>[]).add(node);
    _traverseLevels(node.left, level + 1, levels);
    _traverseLevels(node.right, level + 1, levels);
  }
}

class Physics {
  static void update(TreeNode? node, double time, Size canvasSize) {
    if (node == null) return;
    
    if (!node.dragged) {
      // Scale amplitude based on screen size
      final amplitude = math.min(canvasSize.width, canvasSize.height) * 0.025;
      const frequency = 0.05;
      node.targetX = node.baseX + amplitude * math.sin(time * frequency + node.phase);
      node.targetY = node.baseY + amplitude * math.cos(time * frequency * 0.7 + node.phase) * 0.5;
    }
    
    final dx = node.targetX - node.x;
    final dy = node.targetY - node.y;
    
    node.velocityX += dx * Configuration.getSpringStrength();
    node.velocityY += dy * Configuration.getSpringStrength();
    node.velocityX *= Configuration.getDamping();
    node.velocityY *= Configuration.getDamping();
    
    node.x += node.velocityX;
    node.y += node.velocityY;
    
    update(node.left, time, canvasSize);
    update(node.right, time, canvasSize);
  }
}

class GaussianTreePainter extends CustomPainter {
  final TreeNode? root;
  final Animation<double> animation;
  final TreeNode? draggedNode;
  final Size canvasSize;
  
  GaussianTreePainter({
    required this.root,
    required this.animation,
    this.draggedNode,
    required this.canvasSize,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final time = animation.value * 100000; // Much slower time progression
    Physics.update(root, time, canvasSize);
    
    _drawField(canvas, size);
    if (root != null) {
      _drawConnections(canvas, root!, time);
      _drawNodes(canvas, root!, time);
    }
  }

  void _drawField(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blue.withOpacity(0.1);
    
    // Scale field density based on screen size
    final fieldSpacing = math.max(20, math.min(size.width, size.height) * 0.04);
    
    for (double x = 0; x < size.width; x += fieldSpacing) {
      for (double y = 0; y < size.height; y += fieldSpacing) {
        final value = _fieldValue(root, x, y);
        if (value > 0.1) {
          paint.color = Color.fromARGB(
            (255 * value / 4).round().clamp(0, 255),
            100, 150, 255
          );
          final fieldRadius = (math.min(5, fieldSpacing * 0.15)).toDouble();          
          canvas.drawCircle(Offset(x, y), fieldRadius, paint);
        }
      }
    }
  }

  double _fieldValue(TreeNode? node, double x, double y) {
    if (node == null) return 0;
    
    final dx = x - node.x;
    final dy = y - node.y;
    final sigma = Configuration.getGaussianSpread(canvasSize) * 2;
    final gauss = math.exp(-(dx * dx + dy * dy) / (2 * sigma * sigma));
    
    return gauss + _fieldValue(node.left, x, y) + _fieldValue(node.right, x, y);
  }

  void _drawConnections(Canvas canvas, TreeNode node, double time) {
    final paint = Paint()
      ..strokeWidth = math.max(1, canvasSize.width * 0.002)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (node.left != null) {
      _drawWavy(canvas, paint, node, node.left!, time);
      _drawConnections(canvas, node.left!, time);
    }
    
    if (node.right != null) {
      _drawWavy(canvas, paint, node, node.right!, time);
      _drawConnections(canvas, node.right!, time);
    }
  }

  void _drawWavy(Canvas canvas, Paint paint, TreeNode parent, TreeNode child, double time) {
    final strength = 0.5 + 0.5 * math.sin(time * 0.03 + parent.phase);
    paint.color = Color.fromARGB(
      (100 + 100 * strength).round(),
      150, 150, 255
    );

    const segments = 20;
    final path = Path();
    
    // Scale wave amplitude based on screen size
    final waveAmplitude = math.min(canvasSize.width, canvasSize.height) * 0.008;
    
    for (int i = 0; i <= segments; i++) {
      final t = i / segments;
      final wave = waveAmplitude * math.sin(time * 0.1 + t * math.pi * 2);
      final x = parent.x + t * (child.x - parent.x) + wave * math.sin(t * math.pi);
      final y = parent.y + t * (child.y - parent.y);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    
    paint.strokeWidth = math.max(1.5, canvasSize.width * 0.002);
    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, TreeNode? node, double time) {
    if (node == null) return;
    
    var intensity = 0.7 + 0.3 * math.sin(time * 0.04 + node.phase);
    if (node.dragged) intensity += 0.3;
    
    final radius = Configuration.getGaussianSpread(canvasSize) * intensity;
    
    // Create radial gradient
    final gradient = ui.Gradient.radial(
      Offset(node.x, node.y),
      radius,
      [
        _withAlpha(node.color, intensity),
        _withAlpha(node.color, intensity * 0.5),
        _withAlpha(node.color, 0),
      ],
      [0.0, 0.7, 1.0],
    );
    
    final paint = Paint()..shader = gradient;
    canvas.drawCircle(Offset(node.x, node.y), radius, paint);
    
    // Draw text with responsive font size
    final fontSize = (math.max(12, math.min(canvasSize.width, canvasSize.height) * 0.02)).toDouble();
    final textPainter = TextPainter(
      text: TextSpan(
        text: node.value.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    final textOffset = Offset(
      node.x - textPainter.width / 2,
      node.y - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);
    
    _drawNodes(canvas, node.left, time);
    _drawNodes(canvas, node.right, time);
  }

  Color _withAlpha(Color color, double alpha) {
    return color.withOpacity((alpha * color.opacity).clamp(0.0, 1.0));
  }

  @override
  bool shouldRepaint(GaussianTreePainter oldDelegate) {
    return oldDelegate.animation != animation ||
           oldDelegate.draggedNode != draggedNode ||
           oldDelegate.canvasSize != canvasSize;
  }
}