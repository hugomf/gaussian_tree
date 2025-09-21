//  animated_gaussian_tree.dart  –  compiles on macOS
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/* -------------------------------------------------
 Entry point
-------------------------------------------------- */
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

/* -------------------------------------------------
 Page
-------------------------------------------------- */
class AnimatedGaussianTreePage extends StatefulWidget {
  const AnimatedGaussianTreePage({super.key});

  @override
  State<AnimatedGaussianTreePage> createState() => _AnimatedGaussianTreePageState();
}

class _AnimatedGaussianTreePageState extends State<AnimatedGaussianTreePage>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  final TextEditingController _input = TextEditingController();
  final _key = GlobalKey<GaussianTreeRenderObjectWidgetState>();
  bool _showPanel = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(days: 1),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    _input.dispose();
    super.dispose();
  }

  void _buildFromInput() {
    final values = _input.text
        .split(RegExp(r'[,\s]+'))
        .map(int.tryParse)
        .whereType<int>()
        .toList();

    if (values.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one integer')),
      );
      return;
    }
    _key.currentState?.buildFromValues(values);
  }

  void _resetSample() {
    _key.currentState?.resetSample();
    _input.clear();
  }

  void _randomTree() => _input.text = TreeNode.randomValues();

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Animated Gaussian Tree',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        actions: [
          ElevatedButton.icon(
            onPressed: () => setState(() => _showPanel = !_showPanel),
            icon: Icon(_showPanel ? Icons.close : Icons.add_circle,
                size: isSmall ? 16 : 20),
            label: Text(_showPanel ? 'Close' : 'Add Values',
                style: TextStyle(fontSize: isSmall ? 12 : 14)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                  horizontal: isSmall ? 8 : 16, vertical: 8),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showPanel) _inputPanel(isSmall),
          Expanded(
            child: GaussianTreeRenderObjectWidget(
              key: _key,
              animation: _controller,
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputPanel(bool isSmall) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: EdgeInsets.all(isSmall ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Create Custom Tree',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: isSmall ? 16 : 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(
            controller: _input,
            style: TextStyle(
                color: Colors.white, fontSize: isSmall ? 14 : 16),
            decoration: InputDecoration(
              hintText: isSmall
                  ? 'Enter values (e.g., 50, 30, 70)'
                  : 'Enter values separated by commas (e.g., 50, 30, 70, 20, 40, 60, 80)',
              hintStyle: TextStyle(
                  color: Colors.grey[400], fontSize: isSmall ? 12 : 14),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.blue, width: 2)),
            ),
            onSubmitted: (_) => _buildFromInput(),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _button('Build Tree', Icons.build, Colors.blue, _buildFromInput),
            _button('Reset Sample', Icons.refresh, Colors.grey, _resetSample),
            _button('Random', Icons.shuffle, Colors.green, _randomTree),
          ]),
          const SizedBox(height: 8),
          Text(
            'Tips: Values will be inserted into a binary search tree. Duplicate values will be ignored.',
            style: TextStyle(color: Colors.grey[400], fontSize: isSmall ? 10 : 12),
          ),
        ],
      ),
    );
  }

  Widget _button(String text, IconData icon, Color color, VoidCallback onTap) {
    final isSmall = MediaQuery.sizeOf(context).width < 600;
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: isSmall ? 16 : 20),
      label: Text(text, style: TextStyle(fontSize: isSmall ? 12 : 14)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
            horizontal: isSmall ? 8 : 12, vertical: isSmall ? 4 : 8),
      ),
    );
  }
}

/* -------------------------------------------------
 Render-object wrapper
-------------------------------------------------- */
class GaussianTreeRenderObjectWidget extends StatefulWidget {
  final Animation<double> animation;
  const GaussianTreeRenderObjectWidget({
    super.key,
    required this.animation,
  });

  @override
  State<GaussianTreeRenderObjectWidget> createState() =>
      GaussianTreeRenderObjectWidgetState();
}

class GaussianTreeRenderObjectWidgetState
    extends State<GaussianTreeRenderObjectWidget> {
  /* public API for the page */
  void buildFromValues(List<int> values) =>
      (context.findRenderObject() as GaussianTreeRenderObject)
          .buildFromValues(values);

  void resetSample() =>
      (context.findRenderObject() as GaussianTreeRenderObject)
          .resetSample();

  @override
  Widget build(BuildContext context) {
    return GaussianTreeRenderBox(animation: widget.animation);
  }
}

/* -------------------------------------------------
 Widget → RenderObject
-------------------------------------------------- */
class GaussianTreeRenderBox extends LeafRenderObjectWidget {
  const GaussianTreeRenderBox({super.key, required this.animation});

  final Animation<double> animation;

  @override
  RenderObject createRenderObject(BuildContext context) {
    return GaussianTreeRenderObject(animation);
  }

  @override
  void updateRenderObject(BuildContext context, GaussianTreeRenderObject renderObject) {
    renderObject.animation = animation;
  }
}

/* -------------------------------------------------
 RenderObject
-------------------------------------------------- */
class GaussianTreeRenderObject extends RenderProxyBox {
  GaussianTreeRenderObject(this._animation) {
    _animation.addListener(markNeedsPaint);
    _root = TreeNode.sampleTree();
  }

  /* public API */
  void buildFromValues(List<int> values) {
    _root = TreeNode.buildFromValues(values);
    _size = null;
    markNeedsPaint();
  }

  void resetSample() {
    _root = TreeNode.sampleTree();
    _size = null;
    markNeedsPaint();
  }

  /* fields */
  Animation<double> _animation;
  set animation(Animation<double> value) {
    if (_animation == value) return;
    _animation.removeListener(markNeedsPaint);
    _animation = value..addListener(markNeedsPaint);
  }

  TreeNode? _root;
  Size? _size;
  final _hitNodes = <TreeNode>[];

  double _gaussianSpread = 30;
  TreeNode? _dragged;

  /* hit-test */
  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      for (final n in _hitNodes) {
        final d = (entry.localPosition - Offset(n.x, n.y)).distance;
        if (d <= _gaussianSpread) {
          _dragged = n..dragged = true;
          markNeedsPaint();
          return;
        }
      }
    } else if (event is PointerMoveEvent && _dragged != null) {
      _dragged!
        ..targetX = event.localPosition.dx
        ..targetY = event.localPosition.dy;
      markNeedsPaint();
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      if (_dragged != null) {
        _dragged!.dragged = false;
        _dragged = null;
        markNeedsPaint();
      }
    }
  }

  /* paint */
  @override
  void paint(PaintingContext context, Offset offset) {
    final canvas = context.canvas..save();
    canvas.translate(offset.dx, offset.dy);

    final size = this.size;
    TreeNode._lastSize = size;
    if (_size != size) {
      _size = size;
      _root?.calculatePositions(size.width, size.height);
    }
    _hitNodes.clear();

    final time = _animation.value * 100000;
    _root?.updatePhysics(time, size);

    _gaussianSpread = TreeNode.gaussianSpread(size);
    _drawField(canvas, size);
    _root?.paintConnections(canvas, time);
    _root?.paintNodes(canvas, time, _hitNodes);

    canvas.restore();
  }

  /* helpers */
  void _drawField(Canvas canvas, Size size) {
    final spacing = (size.shortestSide * 0.04).clamp(20.0, 40.0);
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        final v = _root?.fieldValue(x, y, _gaussianSpread) ?? 0;
        if (v > 0.1) {
          paint.color = Color.fromARGB(
            (255 * v / 4).round().clamp(0, 255),
            100,
            150,
            255,
          );
          canvas.drawCircle(Offset(x, y), spacing * 0.15, paint);
        }
      }
    }
  }
}

/* -------------------------------------------------
 TreeNode
-------------------------------------------------- */
class TreeNode {
  TreeNode(this.value, this.color) : phase = _rand.nextDouble() * 2 * math.pi;

  final int value;
  final Color color;
  final double phase;
  TreeNode? left, right;

  double baseX = 0, baseY = 0;
  double x = 0, y = 0;
  double targetX = 0, targetY = 0;
  double velocityX = 0, velocityY = 0;
  bool dragged = false;

  static final _rand = math.Random();
  static final _palette = [
    const Color.fromARGB(180, 255, 100, 100),
    const Color.fromARGB(180, 100, 255, 100),
    const Color.fromARGB(180, 100, 100, 255),
    const Color.fromARGB(180, 255, 255, 100),
    const Color.fromARGB(180, 255, 100, 255),
    const Color.fromARGB(180, 100, 255, 255),
  ];

  static double gaussianSpread(Size s) =>
      (s.shortestSide * 0.03).clamp(20.0, 50.0);

  static String randomValues() {
    final count = 7 + _rand.nextInt(8);
    final vals = <int>{};
    while (vals.length < count) vals.add(1 + _rand.nextInt(100));
    return vals.join(', ');
  }

  static TreeNode buildFromValues(List<int> values) {
    if (values.isEmpty) throw ArgumentError('empty list');
    TreeNode? root;
    var colorIndex = 0;
    for (final v in values) root = _insert(root, v, colorIndex++);
    return root!;
  }

  static TreeNode _insert(TreeNode? node, int value, int colorIndex) {
    if (node == null) {
      return TreeNode(value, _palette[colorIndex % _palette.length]);
    }
    if (value < node.value) {
      node.left = _insert(node.left, value, colorIndex);
    } else if (value > node.value) {
      node.right = _insert(node.right, value, colorIndex);
    }
    return node;
  }

  static TreeNode sampleTree() =>
      buildFromValues([50, 30, 70, 20, 40, 60, 80, 10, 45, 55, 90]);

  void calculatePositions(double width, double height) {
    final levels = <int, List<TreeNode>>{};
    _collectLevels(0, levels);
    final topMargin = height * 0.1;
    final availH = height - topMargin;
    final levelH = levels.isEmpty ? height * 0.15 : availH / levels.length;

    levels.forEach((level, nodes) {
      final y = topMargin + level * levelH;
      final leftMargin = width * 0.05;
      final availW = width - 2 * leftMargin;
      final spacing = availW / (nodes.length + 1);

      for (int i = 0; i < nodes.length; i++) {
        final n = nodes[i];
        n
          ..baseX = leftMargin + spacing * (i + 1)
          ..baseY = y
          ..targetX = n.baseX
          ..targetY = n.baseY
          ..x = n.baseX
          ..y = n.baseY;
      }
    });
  }

  void _collectLevels(int level, Map<int, List<TreeNode>> out) {
    out.putIfAbsent(level, () => []).add(this);
    left?._collectLevels(level + 1, out);
    right?._collectLevels(level + 1, out);
  }

  void updatePhysics(double time, Size canvas) {
    if (!dragged) {
      final amp = canvas.shortestSide * 0.025;
      const freq = 0.05;
      targetX = baseX + amp * math.sin(time * freq + phase);
      targetY = baseY + amp * math.cos(time * freq * 0.7 + phase) * 0.5;
    }
    const spring = 0.15, damping = 0.85;
    velocityX += (targetX - x) * spring;
    velocityY += (targetY - y) * spring;
    velocityX *= damping;
    velocityY *= damping;
    x += velocityX;
    y += velocityY;
    left?.updatePhysics(time, canvas);
    right?.updatePhysics(time, canvas);
  }

  double fieldValue(double px, double py, double sigma) {
    final dx = px - x, dy = py - y;
    final g = math.exp(-(dx * dx + dy * dy) / (2 * sigma * sigma));
    return g + (left?.fieldValue(px, py, sigma) ?? 0) + (right?.fieldValue(px, py, sigma) ?? 0);
  }

  void paintConnections(Canvas canvas, double time) {
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    void wire(TreeNode parent, TreeNode? child) {
      if (child == null) return;
      final strength = 0.5 + 0.5 * math.sin(time * 0.03 + parent.phase);
      paint
        ..color = Color.fromARGB(
            (100 + 100 * strength).round(), 150, 150, 255)
        ..strokeWidth = (_lastSize!.shortestSide * 0.002).clamp(1.5, 3);

      final path = Path();
      const segs = 20;
      final amp = _lastSize!.shortestSide * 0.008;
      for (int i = 0; i <= segs; i++) {
        final t = i / segs;
        final wave = amp * math.sin(time * 0.1 + t * math.pi * 2);
        final px = parent.x + t * (child.x - parent.x) + wave * math.sin(t * math.pi);
        final py = parent.y + t * (child.y - parent.y);
        i == 0 ? path.moveTo(px, py) : path.lineTo(px, py);
      }
      canvas.drawPath(path, paint);
      wire(child, child.left);
      wire(child, child.right);
    }

    wire(this, left);
    wire(this, right);
  }

  void paintNodes(Canvas canvas, double time, List<TreeNode> hitList) {
    final intensity = 0.7 + 0.3 * math.sin(time * 0.04 + phase) + (dragged ? 0.3 : 0);
    final radius = gaussianSpread(_lastSize!) * intensity;
    final gradient = ui.Gradient.radial(
      Offset(x, y),
      radius,
      [
        color.withOpacity((intensity * color.opacity).clamp(0, 1)),
        color.withOpacity((intensity * 0.5 * color.opacity).clamp(0, 1)),
        color.withOpacity(0),
      ],
      [0, 0.7, 1],
    );
    final paint = Paint()..shader = gradient;
    canvas.drawCircle(Offset(x, y), radius, paint);
    hitList.add(this);

    final fontSize = (_lastSize!.shortestSide * 0.02).clamp(12.0, 24.0);
    final tp = TextPainter(
      text: TextSpan(
        text: value.toString(),
        style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));

    left?.paintNodes(canvas, time, hitList);
    right?.paintNodes(canvas, time, hitList);
  }

  static Size? _lastSize;
}