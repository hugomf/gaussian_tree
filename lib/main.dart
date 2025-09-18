import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:collection/collection.dart';
import 'package:flutter/scheduler.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Animated Gaussian Tree',
      theme: ThemeData.dark(),
      home: const AnimatedGaussianTreePage(),
    );
  }
}

/// Constants for configuration
class _AppConstants {
  static const animationDuration = Duration(seconds: 1000);
  static const topMarginFraction = 0.1;
  static const sideMarginFraction = 0.05;
  static const levelHeightFraction = 0.15;
  static const fieldSpacingFraction = 0.04;
  static const minFieldSpacing = 20.0;
  static const waveAmplitudeFraction = 0.008;
  static const fontSizeFraction = 0.02;
  static const minFontSize = 12.0;
  static const strokeWidthFraction = 0.002;
  static const minStrokeWidth = 1.0;
  static const inputPanelHeight = 200.0;
  static const gaussianSpreadFraction = 0.03;
  static const minGaussianSpread = 20.0;
  static const maxGaussianSpread = 50.0;
}

class AnimatedGaussianTreePage extends StatefulWidget {
  const AnimatedGaussianTreePage({super.key});

  @override
  State<AnimatedGaussianTreePage> createState() => _AnimatedGaussianTreePageState();
}

class _AnimatedGaussianTreePageState extends State<AnimatedGaussianTreePage>
    with TickerProviderStateMixin {
  late final AnimationController _animationController;
  TreeNode? _root;
  TreeNode? _draggedNode;
  final _inputController = TextEditingController();
  bool _showInputPanel = false;
  String? _lastInput;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: _AppConstants.animationDuration,
      vsync: this,
    )..repeat();
    _root = SampleTreeBuilder.build();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _handlePanStart(DragStartDetails details, Size canvasSize) {
    setState(() {
      _draggedNode = _findNodeAt(details.localPosition, canvasSize);
      _draggedNode?.dragged = true;
    });
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (_draggedNode == null) return;
    setState(() {
      _draggedNode!
        ..targetX = details.localPosition.dx
        ..targetY = details.localPosition.dy;
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_draggedNode == null) return;
    setState(() {
      _draggedNode!.dragged = false;
      _draggedNode = null;
    });
  }

  void _buildTreeFromInput(String input, Size canvasSize) {
    if (input == _lastInput) return; // Avoid rebuilding same input
    _lastInput = input;
    final values = _parseInput(input);
    if (values.isEmpty) return;
    setState(() {
      _root = TreeBuilder.buildFromValues(values);
      PositionCalculator.calculate(_root!, canvasSize);
    });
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
        const SnackBar(
          content: Text('Invalid input. Please enter numbers separated by commas or spaces.'),
          duration: Duration(seconds: 2),
        ),
      );
      return [];
    }
  }

  void _resetToSampleTree(Size canvasSize) {
    setState(() {
      _root = SampleTreeBuilder.build();
      PositionCalculator.calculate(_root!, canvasSize);
      _inputController.clear();
      _lastInput = null;
    });
  }

  TreeNode? _findNodeAt(Offset position, Size canvasSize) {
    return _findNodeRecursive(
      _root,
      position.dx,
      position.dy,
      Configuration.getGaussianSpread(canvasSize),
    );
  }

  TreeNode? _findNodeRecursive(TreeNode? node, double x, double y, double gaussianSpread) {
    if (node == null) return null;
    final distance = math.sqrt(math.pow(x - node.x, 2) + math.pow(y - node.y, 2));
    if (distance <= gaussianSpread) return node;
    return _findNodeRecursive(node.left, x, y, gaussianSpread) ??
        _findNodeRecursive(node.right, x, y, gaussianSpread);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Animated Gaussian Tree',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        backgroundColor: Colors.grey[900],
        elevation: 4,
        actions: [_buildInputToggleButton(context)],
      ),
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final canvasSize = Size(
            constraints.maxWidth,
            constraints.maxHeight - (_showInputPanel ? _AppConstants.inputPanelHeight : 0),
          );

          // Schedule position calculation after layout
          SchedulerBinding.instance.addPostFrameCallback((_) {
            if (_root != null) {
              PositionCalculator.calculate(_root!, canvasSize);
            }
          });

          return Column(
            children: [
              if (_showInputPanel) _buildInputPanel(canvasSize),
              Expanded(
                child: GestureDetector(
                  onPanStart: (details) => _handlePanStart(details, canvasSize),
                  onPanUpdate: _handlePanUpdate,
                  onPanEnd: _handlePanEnd,
                  child: CustomPaint(
                    size: canvasSize,
                    painter: GaussianTreePainter(
                      root: _root,
                      animation: _animationController,
                      draggedNode: _draggedNode,
                      canvasSize: canvasSize,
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

  Widget _buildInputToggleButton(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ElevatedButton.icon(
        onPressed: () => setState(() => _showInputPanel = !_showInputPanel),
        icon: Icon(
          _showInputPanel ? Icons.close : Icons.add_circle,
          size: isSmallScreen ? 16 : 20,
          semanticLabel: _showInputPanel ? 'Close input panel' : 'Open input panel',
        ),
        label: Text(
          _showInputPanel ? 'Close' : 'Add Values',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isSmallScreen ? 12 : 14,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          elevation: 2,
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 8 : 16,
            vertical: 8,
          ),
        ),
      ),
    );
  }

  Widget _buildInputPanel(Size canvasSize) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      margin: const EdgeInsets.all(8),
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
              fontSize: isSmallScreen ? 16 : 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _inputController,
            style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
            decoration: InputDecoration(
              hintText: isSmallScreen
                  ? 'Enter values (e.g., 50, 30, 70)'
                  : 'Enter values separated by commas (e.g., 50, 30, 70, 20, 40, 60, 80)',
              hintStyle: TextStyle(
                color: Colors.grey[400],
                fontSize: isSmallScreen ? 12 : 14,
              ),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.blue, width: 2),
              ),
            ),
            onChanged: (value) {
              // Debounce input to prevent excessive updates
              Future.delayed(const Duration(milliseconds: 500), () {
                if (value.isNotEmpty && value == _inputController.text) {
                  _buildTreeFromInput(value, canvasSize);
                }
              });
            },
            onSubmitted: (value) {
              if (value.isNotEmpty) _buildTreeFromInput(value, canvasSize);
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildButton(
                icon: Icons.build,
                label: 'Build Tree',
                color: Colors.blue,
                semanticLabel: 'Build tree from input',
                onPressed: () {
                  if (_inputController.text.isNotEmpty) {
                    _buildTreeFromInput(_inputController.text, canvasSize);
                  }
                },
                isSmallScreen: isSmallScreen,
              ),
              _buildButton(
                icon: Icons.refresh,
                label: 'Reset Sample',
                color: Colors.grey[700]!,
                semanticLabel: 'Reset to sample tree',
                onPressed: () => _resetToSampleTree(canvasSize),
                isSmallScreen: isSmallScreen,
              ),
              _buildButton(
                icon: Icons.shuffle,
                label: 'Random',
                color: Colors.green,
                semanticLabel: 'Generate random values',
                onPressed: () {
                  _inputController.text = TreeBuilder.generateRandomValues();
                  _buildTreeFromInput(_inputController.text, canvasSize);
                },
                isSmallScreen: isSmallScreen,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tips: Values will be inserted into a binary search tree. Duplicate values will be ignored.',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: isSmallScreen ? 10 : 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String label,
    required Color color,
    required String semanticLabel,
    required VoidCallback onPressed,
    required bool isSmallScreen,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: isSmallScreen ? 16 : 20, semanticLabel: semanticLabel),
      label: Text(
        label,
        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 8 : 12,
          vertical: isSmallScreen ? 4 : 8,
        ),
      ),
    );
  }
}

class Configuration {
  static double getGaussianSpread(Size canvasSize) =>
      (math.min(canvasSize.width, canvasSize.height) * _AppConstants.gaussianSpreadFraction)
          .clamp(_AppConstants.minGaussianSpread, _AppConstants.maxGaussianSpread);

  static const double springStrength = 0.15;
  static const double damping = 0.85;
  static const int fps = 20;
}

class ColorPalette {
  static const List<Color> colors = [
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
    final usedColors = <Color>[];
    TreeNode? root;
    for (final value in values) {
      root = _insertNode(root, value, usedColors);
    }
    return root!;
  }

  static TreeNode _insertNode(TreeNode? node, int value, List<Color> usedColors) {
    if (node == null) {
      final color = ColorPalette.colors[usedColors.length % ColorPalette.colors.length];
      usedColors.add(color);
      return TreeNode(value, color);
    }
    if (value < node.value) {
      node.left = _insertNode(node.left, value, usedColors);
    } else if (value > node.value) {
      node.right = _insertNode(node.right, value, usedColors);
    }
    return node;
  }

  static String generateRandomValues() {
    final random = math.Random();
    final count = 7 + random.nextInt(8);
    final values = <int>{};
    while (values.length < count) {
      values.add(1 + random.nextInt(100));
    }
    return values.join(', ');
  }
}

class SampleTreeBuilder {
  static TreeNode build() {
    final root = TreeNode(50, ColorPalette.colors[0])
      ..left = TreeNode(30, ColorPalette.colors[1])
      ..right = TreeNode(70, ColorPalette.colors[1]);

    root.left!
      ..left = TreeNode(20, ColorPalette.colors[2])
      ..right = TreeNode(40, ColorPalette.colors[2]);

    root.right!
      ..left = TreeNode(60, ColorPalette.colors[2])
      ..right = TreeNode(80, ColorPalette.colors[2]);

    root.left!.left!.left = TreeNode(10, ColorPalette.colors[3]);
    root.left!.right!.right = TreeNode(45, ColorPalette.colors[3]);
    root.right!.left!.left = TreeNode(55, ColorPalette.colors[3]);
    root.right!.right!.right = TreeNode(90, ColorPalette.colors[3]);

    return root;
  }
}

class PositionCalculator {
  static void calculate(TreeNode root, Size canvasSize) {
    final levels = <int, List<TreeNode>>{};
    _traverseLevels(root, 0, levels);

    final topMargin = canvasSize.height * _AppConstants.topMarginFraction;
    final availableHeight = canvasSize.height - topMargin;
    final levelHeight =
        levels.isNotEmpty ? availableHeight / levels.length : canvasSize.height * _AppConstants.levelHeightFraction;

    levels.forEach((level, nodes) {
      final y = topMargin + level * levelHeight;
      final leftMargin = canvasSize.width * _AppConstants.sideMarginFraction;
      final availableWidth = canvasSize.width - (leftMargin * 2);
      final spacing = availableWidth / (nodes.length + 1);

      for (var i = 0; i < nodes.length; i++) {
        final node = nodes[i];
        node
          ..baseX = leftMargin + spacing * (i + 1)
          ..baseY = y
          ..targetX = node.baseX
          ..targetY = node.baseY
          ..x = node.baseX
          ..y = node.baseY;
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
      final amplitude = math.min(canvasSize.width, canvasSize.height) * 0.025;
      const frequency = 0.05;
      node
        ..targetX = node.baseX + amplitude * math.sin(time * frequency + node.phase)
        ..targetY = node.baseY + amplitude * math.cos(time * frequency * 0.7 + node.phase) * 0.5;
    }

    node
      ..velocityX += (node.targetX - node.x) * Configuration.springStrength
      ..velocityY += (node.targetY - node.y) * Configuration.springStrength
      ..velocityX *= Configuration.damping
      ..velocityY *= Configuration.damping
      ..x += node.velocityX
      ..y += node.velocityY;

    update(node.left, time, canvasSize);
    update(node.right, time, canvasSize);
  }
}

class GaussianTreePainter extends CustomPainter {
  final TreeNode? root;
  final Animation<double> animation;
  final TreeNode? draggedNode;
  final Size canvasSize;
  final Map<Offset, double> _fieldCache = {};

  GaussianTreePainter({
    required this.root,
    required this.animation,
    this.draggedNode,
    required this.canvasSize,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final time = animation.value * 100000;
    Physics.update(root, time, canvasSize);
    _fieldCache.clear(); // Clear cache on each paint to prevent memory leaks
    _drawField(canvas);
    if (root != null) {
      _drawConnections(canvas, root!, time);
      _drawNodes(canvas, root!, time);
    }
  }

  void _drawField(Canvas canvas) {
    final paint = Paint()..color = Colors.blue.withOpacity(0.1);
    final fieldSpacing = math.max(_AppConstants.minFieldSpacing,
        math.min(canvasSize.width, canvasSize.height) * _AppConstants.fieldSpacingFraction);

    for (var x = 0.0; x < canvasSize.width; x += fieldSpacing) {
      for (var y = 0.0; y < canvasSize.height; y += fieldSpacing) {
        final offset = Offset(x, y);
        final value = _fieldCache.putIfAbsent(offset, () => _fieldValue(root, x, y));
        if (value > 0.1) {
          paint.color = Color.fromARGB(
            (255 * value / 4).round().clamp(0, 255),
            100,
            150,
            255,
          );
          canvas.drawCircle(
            offset,
            math.min(5, fieldSpacing * 0.15),
            paint,
          );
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
      ..strokeWidth = math.max(_AppConstants.minStrokeWidth, canvasSize.width * _AppConstants.strokeWidthFraction)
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
    paint
      ..color = Color.fromARGB((100 + 100 * strength).round(), 150, 150, 255)
      ..strokeWidth = math.max(1.5, canvasSize.width * _AppConstants.strokeWidthFraction);

    const segments = 20;
    final path = Path();
    final waveAmplitude = math.min(canvasSize.width, canvasSize.height) * _AppConstants.waveAmplitudeFraction;

    for (var i = 0; i <= segments; i++) {
      final t = i / segments;
      final wave = waveAmplitude * math.sin(time * 0.1 + t * math.pi * 2);
      final x = parent.x + t * (child.x - parent.x) + wave * math.sin(t * math.pi);
      final y = parent.y + t * (child.y - parent.y);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, TreeNode? node, double time) {
    if (node == null) return;

    final intensity = (node.dragged ? 1.0 : 0.7) + 0.3 * math.sin(time * 0.04 + node.phase);
    final radius = Configuration.getGaussianSpread(canvasSize) * intensity;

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

    canvas.drawCircle(
      Offset(node.x, node.y),
      radius,
      Paint()..shader = gradient,
    );

    final fontSize = math.max(_AppConstants.minFontSize,
        math.min(canvasSize.width, canvasSize.height) * _AppConstants.fontSizeFraction);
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

    textPainter
      ..layout()
      ..paint(canvas, Offset(node.x - textPainter.width / 2, node.y - textPainter.height / 2));

    _drawNodes(canvas, node.left, time);
    _drawNodes(canvas, node.right, time);
  }

  Color _withAlpha(Color color, double alpha) =>
      color.withOpacity((alpha * color.opacity).clamp(0.0, 1.0));

  @override
  bool shouldRepaint(GaussianTreePainter oldDelegate) =>
      oldDelegate.animation != animation ||
      oldDelegate.draggedNode != draggedNode ||
      oldDelegate.canvasSize != canvasSize ||
      !const DeepCollectionEquality().equals(oldDelegate.root, root);
}