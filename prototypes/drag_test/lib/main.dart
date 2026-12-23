// THROWAWAY prototype for the M0 drag test. None of this code goes into the app.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DragTestApp());
}

const _cobalt = Color(0xFF2348BD);
const _ink = Color(0xFF14204A);
const _bench = Color(0xFFEDF2FC);
const _marigold = Color(0xFFFFB31F);

enum Kind {
  move('Move forward', 'تقدّم', Color(0xFF2D5BE3), Icons.arrow_upward, 0),
  turn('Turn right', 'استدر يمينًا', Color(0xFF2D5BE3), Icons.turn_right, 0),
  repair('Repair', 'أصلِح', Color(0xFFC93A22), Icons.build, 0),
  repeat('Repeat', 'كرّر', Color(0xFF0B7A64), Icons.repeat, 1),
  when('If', 'إذا', Color(0xFF7A3CC2), Icons.call_split, 1),
  whenElse('If/else', 'إذا/وإلا', Color(0xFF7A3CC2), Icons.call_split, 2);

  const Kind(this.en, this.ar, this.color, this.icon, this.bodies);
  final String en, ar;
  final Color color;
  final IconData icon;
  final int bodies;
}

class Block {
  Block(this.kind) : bodies = List.generate(kind.bodies, (_) => []);
  final Kind kind;
  final List<List<Block>> bodies;
  int count = 3;
  bool asksBroken = false;
  bool right = true;

  /// Depth of the deepest container inside, counting this one.
  int get containerDepth {
    if (kind.bodies == 0) return 0;
    var deepest = 0;
    for (final block in bodies.expand((body) => body)) {
      if (block.containerDepth > deepest) deepest = block.containerDepth;
    }
    return deepest + 1;
  }

  int get height {
    var deepest = 0;
    for (final block in bodies.expand((body) => body)) {
      if (block.height > deepest) deepest = block.height;
    }
    return deepest + 1;
  }

  bool contains(List<Block> list) => bodies.any((body) => identical(body, list) || body.any((b) => b.contains(list)));

  String get code => switch (kind) {
    Kind.move => 'm',
    Kind.turn => right ? 'r' : 'l',
    Kind.repair => 'f',
    Kind.repeat => '$count(${codeOf(bodies[0])})',
    Kind.when => '${asksBroken ? 'b' : 'p'}(${codeOf(bodies[0])})',
    Kind.whenElse => '${asksBroken ? 'b' : 'p'}(${codeOf(bodies[0])}|${codeOf(bodies[1])})',
  };
}

String codeOf(List<Block> blocks) => blocks.map((block) => block.code).join();

/// The level 10 program. Building it needs six drops.
const goal = '8(p(m|r)b(f))';
const fewestDrops = 6;

class Gap {
  Gap(this.list, this.index, this.depth, this.key);
  final List<Block> list;
  final int index, depth;
  final GlobalKey key;
}

class DragTestApp extends StatefulWidget {
  const DragTestApp({super.key});
  @override
  State<DragTestApp> createState() => _DragTestAppState();
}

class _DragTestAppState extends State<DragTestApp> {
  var arabic = true;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Directionality(
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
      child: DragTestPage(arabic: arabic, onLanguage: () => setState(() => arabic = !arabic)),
    ),
  );
}

class DragTestPage extends StatefulWidget {
  const DragTestPage({required this.arabic, required this.onLanguage, super.key});
  final bool arabic;
  final VoidCallback onLanguage;
  @override
  State<DragTestPage> createState() => _DragTestPageState();
}

class _DragTestPageState extends State<DragTestPage> {
  final program = <Block>[];
  final scroll = ScrollController();
  final benchKey = GlobalKey();
  final watch = Stopwatch();
  final results = <String>[];
  var gaps = <Gap>[];
  final gapKeys = <String, GlobalKey>{};
  Gap? target;
  Block? dragged;
  var drops = 0;
  Timer? scrollTimer;
  Timer? clock;

  String t(String en, String ar) => widget.arabic ? ar : en;

  @override
  void initState() {
    super.initState();
    clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (watch.isRunning) setState(() {});
    });
  }

  @override
  void dispose() {
    clock?.cancel();
    scrollTimer?.cancel();
    scroll.dispose();
    super.dispose();
  }

  void clear() => setState(() {
    program.clear();
    drops = 0;
    watch
      ..stop()
      ..reset();
  });

  void start(Block block) {
    watch.start();
    setState(() => dragged = block);
  }

  void end() {
    scrollTimer?.cancel();
    scrollTimer = null;
    if (mounted) {
      setState(() {
        dragged = null;
        target = null;
      });
    }
  }

  bool fits(Block block, Gap gap) {
    if (block.contains(gap.list)) return false;
    if (gap.depth + block.height - 1 > 3) return false;
    return block.kind.bodies == 0 || gap.depth + block.containerDepth - 1 <= 2;
  }

  /// Takes the block from the drag itself: for a block already on the bench, Flutter
  /// reports the first move before [start] has set [dragged].
  void follow(Block block, Offset pointer) {
    aim(block, pointer);
    autoScroll(block, pointer);
  }

  /// Chooses the landing place nearest to the finger.
  void aim(Block block, Offset pointer) {
    Gap? best;
    var bestDistance = double.infinity;
    for (final gap in gaps) {
      final box = gap.key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !fits(block, gap)) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      final distance = pointer.dy < top ? top - pointer.dy : (pointer.dy > bottom ? pointer.dy - bottom : 0.0);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = gap;
      }
    }
    if (best?.list != target?.list || best?.index != target?.index) setState(() => target = best);
  }

  void autoScroll(Block block, Offset pointer) {
    final box = benchKey.currentContext!.findRenderObject()! as RenderBox;
    final y = box.globalToLocal(pointer).dy;
    final speed = y < 56 ? -9.0 : (y > box.size.height - 56 ? 9.0 : 0.0);
    scrollTimer?.cancel();
    if (speed == 0) return;
    scrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!scroll.hasClients) return;
      scroll.jumpTo((scroll.offset + speed).clamp(0, scroll.position.maxScrollExtent));
      // The blocks move under a finger that stays still.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && dragged != null && scrollTimer != null) aim(block, pointer);
      });
    });
  }

  bool detach(Block block, List<Block> list) =>
      list.remove(block) || list.any((other) => other.bodies.any((body) => detach(block, body)));

  void drop(Block block) {
    final place = target;
    if (place == null) return;
    setState(() {
      var index = place.index;
      final old = place.list.indexOf(block);
      if (old >= 0 && old < index) index--;
      detach(block, program);
      place.list.insert(index, block);
      drops++;
    });
    check();
  }

  void check() {
    if (codeOf(program) != goal || !watch.isRunning) return;
    watch.stop();
    setState(() => results.add('${watch.elapsed.inSeconds} s, +${drops - fewestDrops}'));
  }

  void change(VoidCallback action) {
    watch.start();
    setState(action);
    check();
  }

  @override
  Widget build(BuildContext context) {
    gaps = [];
    return Scaffold(
      backgroundColor: _cobalt,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(flex: 40, child: header()),
            Expanded(flex: 42, child: bench()),
            palette(),
          ],
        ),
      ),
    );
  }

  Widget header() => Padding(
    padding: const EdgeInsets.all(12),
    child: DefaultTextStyle(
      style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FilledButton(onPressed: widget.onLanguage, child: Text(widget.arabic ? 'English' : 'العربية')),
                const SizedBox(width: 8),
                FilledButton(onPressed: clear, child: Text(t('Clear', 'مسح'))),
                const Spacer(),
                Text('${watch.elapsed.inSeconds} s'),
              ],
            ),
            const SizedBox(height: 8),
            Text(t('Build this program:', 'المطلوب بناء هذا البرنامج:')),
            Text(
              t(
                'Repeat 8 times\n    If path ahead is clear: Move forward\n    Else: Turn right\n    If on a broken machine: Repair',
                'كرّر 8 مرات\n    إذا الطريق أمامه سالك: تقدّم\n    وإلا: استدر يمينًا\n    إذا هنا آلة معطّلة: أصلِح',
              ),
            ),
            if (results.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t('Finished (time, extra moves):', 'النتائج (الوقت، الحركات الزائدة):')),
              for (final (i, result) in results.indexed) Text('${i + 1}.  $result'),
            ],
          ],
        ),
      ),
    ),
  );

  Widget bench() => DragTarget<Block>(
    onMove: (details) => follow(details.data, details.offset),
    onLeave: (_) {
      scrollTimer?.cancel();
      scrollTimer = null;
      setState(() => target = null);
    },
    onAcceptWithDetails: (details) => drop(details.data),
    builder: (context, _, _) => Container(
      key: benchKey,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: _bench,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 60),
        child: body(program, 1),
      ),
    ),
  );

  Widget body(List<Block> list, int depth) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < list.length; i++) ...[gap(list, i, depth), blockView(list[i], depth)],
      gap(list, list.length, depth),
      if (list.isEmpty) const SizedBox(height: 26),
    ],
  );

  Widget gap(List<Block> list, int index, int depth) {
    final key = gapKeys['${identityHashCode(list)}/$index'] ??= GlobalKey();
    final gap = Gap(list, index, depth, key);
    gaps.add(gap);
    final active = identical(target?.list, list) && target?.index == index;
    return AnimatedContainer(
      key: gap.key,
      duration: const Duration(milliseconds: 90),
      height: active ? 30 : 5,
      margin: EdgeInsets.symmetric(vertical: active ? 3 : 0),
      decoration: BoxDecoration(color: active ? _marigold : Colors.transparent, borderRadius: BorderRadius.circular(8)),
    );
  }

  Widget blockView(Block block, int depth) {
    final look = face(block, depth);
    return LongPressDraggable<Block>(
      data: block,
      maxSimultaneousDrags: dragged == null || identical(dragged, block) ? 1 : 0,
      delay: const Duration(milliseconds: 350),
      dragAnchorStrategy: pointerDragAnchorStrategy,
      feedback: feedback(block),
      onDragStarted: () => start(block),
      onDragEnd: (_) => end(),
      child: Opacity(opacity: identical(dragged, block) ? 0.35 : 1, child: look),
    );
  }

  Widget face(Block block, int depth) {
    final kind = block.kind;
    final header = Row(
      children: [
        const SizedBox(width: 10),
        Icon(kind == Kind.turn && !block.right ? Icons.turn_left : kind.icon, color: Colors.white, size: 22),
        const SizedBox(width: 8),
        Expanded(child: label(block)),
        Draggable<Block>(
          data: block,
          maxSimultaneousDrags: dragged == null || identical(dragged, block) ? 1 : 0,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: feedback(block),
          onDragStarted: () => start(block),
          onDragEnd: (_) => end(),
          child: const SizedBox(width: 48, height: 48, child: Icon(Icons.drag_indicator, color: Colors.white70)),
        ),
      ],
    );
    return Container(
      decoration: BoxDecoration(color: kind.color, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          for (var i = 0; i < block.bodies.length; i++) ...[
            if (i == 1)
              Padding(
                padding: const EdgeInsets.all(6),
                child: Text(t('Else', 'وإلا'), style: _white),
              ),
            Container(
              margin: const EdgeInsetsDirectional.only(start: 12),
              padding: const EdgeInsetsDirectional.only(start: 5),
              decoration: const BoxDecoration(
                color: _bench,
                borderRadius: BorderRadiusDirectional.horizontal(start: Radius.circular(8)),
              ),
              child: body(block.bodies[i], depth + 1),
            ),
          ],
          if (kind.bodies > 0) const SizedBox(height: 14),
        ],
      ),
    );
  }

  static const _white = TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15);

  Widget label(Block block) {
    Widget chip(String text, VoidCallback onTap) => GestureDetector(
      onTap: () => change(onTap),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(9)),
        child: Text(
          text,
          style: const TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
    );
    final question = block.asksBroken
        ? t('on a broken machine', 'هنا آلة معطّلة')
        : t('path ahead is clear', 'الطريق أمامه سالك');
    return switch (block.kind) {
      Kind.repeat => Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(t('Repeat', 'كرّر'), style: _white),
          chip(
            widget.arabic && block.count == 2 ? 'مرتين' : '${block.count}',
            () => block.count = block.count == 9 ? 2 : block.count + 1,
          ),
          if (!widget.arabic || block.count > 2) Text(t('times', 'مرات'), style: _white),
        ],
      ),
      Kind.when || Kind.whenElse => Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(t('If', 'إذا'), style: _white),
          chip(question, () => block.asksBroken = !block.asksBroken),
        ],
      ),
      Kind.turn => GestureDetector(
        onTap: () => change(() => block.right = !block.right),
        child: Text(block.right ? t('Turn right', 'استدر يمينًا') : t('Turn left', 'استدر يسارًا'), style: _white),
      ),
      _ => Text(t(block.kind.en, block.kind.ar), style: _white),
    };
  }

  /// Drawn above the finger, so the finger does not hide the landing place.
  Widget feedback(Block block) => Transform.translate(
    offset: const Offset(-80, -58),
    child: Material(
      color: block.kind.color,
      elevation: 8,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(block.kind.icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Text(t(block.kind.en, block.kind.ar), style: _white),
          ],
        ),
      ),
    ),
  );

  Widget palette() => DragTarget<Block>(
    onAcceptWithDetails: (details) => setState(() {
      if (detach(details.data, program)) drops++;
    }),
    builder: (context, _, _) => Container(
      height: 92,
      color: Colors.white,
      child: Stack(
        children: [
          // Stays in place during a drag: removing it would lose the end of the drag.
          Opacity(
            opacity: dragged == null ? 1 : 0,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(8),
              children: [for (final kind in Kind.values) tile(kind)],
            ),
          ),
          if (dragged != null)
            Center(
              child: Text(
                t('Drop here to delete', 'أفلت هنا للحذف'),
                style: const TextStyle(color: _ink, fontSize: 16),
              ),
            ),
        ],
      ),
    ),
  );

  Widget tile(Kind kind) {
    final block = Block(kind);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Draggable<Block>(
        data: block,
        affinity: Axis.vertical,
        maxSimultaneousDrags: dragged == null ? 1 : 0,
        dragAnchorStrategy: pointerDragAnchorStrategy,
        feedback: feedback(block),
        onDragStarted: () => start(block),
        onDragEnd: (_) => end(),
        child: SizedBox(
          width: 60,
          child: Column(
            children: [
              Container(
                height: 48,
                decoration: BoxDecoration(color: kind.color, borderRadius: BorderRadius.circular(10)),
                child: Center(child: Icon(kind.icon, color: Colors.white)),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    t(kind.en.split(' ').first, kind == Kind.turn ? 'استدر' : kind.ar),
                    style: const TextStyle(fontSize: 12, color: _ink, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
