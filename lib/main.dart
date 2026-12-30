import 'dart:math';
import 'package:flutter/material.dart';
import 'game/ludo_engine.dart';
import 'screens/arena_pages.dart';

void main() => runApp(const LudoArenaApp());

const colors = [Color(0xFFE53945), Color(0xFF159B63), Color(0xFFFFB300), Color(0xFF2878D0)];
const names = ['Coral', 'Jade', 'Sun', 'Sky'];

class LudoArenaApp extends StatelessWidget {
  const LudoArenaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LudoArena',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6757D9)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xFFF6F5FB)),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('LUDOARENA', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2, color: Color(0xFF6757D9))),
          IconButton(onPressed: () => _open(context, const SettingsScreen()), icon: const Icon(Icons.settings_rounded, color: Color(0xFF77738B))),
        ]),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF5142C4), Color(0xFF9A69E8)]),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: const Color(0xFF6757D9).withValues(alpha: .22), blurRadius: 22, offset: const Offset(0, 10))],
          ),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('READY, PLAYER?', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              SizedBox(height: 8),
              Text('Roll into\nyour next win.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.08, fontWeight: FontWeight.w900)),
              SizedBox(height: 10),
              Text('A fresh board. A little luck. A lot of fun.', style: TextStyle(color: Colors.white, fontSize: 11, height: 1.35)),
            ])),
            const SizedBox(width: 8),
            const Icon(Icons.casino_rounded, color: Colors.white, size: 78),
          ]),
        ),
        const SizedBox(height: 24),
        const Text('CHOOSE YOUR GAME', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1, color: Color(0xFF77738B), fontSize: 11)),
        const SizedBox(height: 10),
        _ModeCard(icon: Icons.smart_toy_rounded, title: 'Play vs Computer', subtitle: 'Challenge three computer opponents', color: const Color(0xFF6757D9), onTap: () => _open(context, const GameScreen())),
        const SizedBox(height: 11),
        _ModeCard(icon: Icons.people_alt_rounded, title: 'Local Pass & Play', subtitle: 'Play together on one device • setup in progress', color: const Color(0xFF20A879), onTap: () => _open(context, const SocialLobbyScreen())),
        const SizedBox(height: 11),
        _ModeCard(icon: Icons.public_rounded, title: 'Online & Friends', subtitle: 'Private rooms and matchmaking • coming soon', color: const Color(0xFF477DE8), onTap: () => _open(context, const SocialLobbyScreen())),
        const SizedBox(height: 22),
        const Text('YOUR ARENA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1, color: Color(0xFF77738B), fontSize: 11)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _QuickTile(icon: Icons.person_rounded, title: 'Profile', onTap: () => _open(context, const ProfileScreen()))),
          const SizedBox(width: 10),
          Expanded(child: _QuickTile(icon: Icons.card_giftcard_rounded, title: 'Rewards', onTap: () => _open(context, const RewardsScreen()))),
          const SizedBox(width: 10),
          Expanded(child: _QuickTile(icon: Icons.tune_rounded, title: 'Settings', onTap: () => _open(context, const SettingsScreen()))),
        ]),
        const SizedBox(height: 20),
        Text('Original casual game • No cash stakes or cash prizes', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.blueGrey.shade400)),
      ]),
    ))),
  );
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
        child: Column(children: [
          Icon(icon, color: const Color(0xFF6757D9), size: 23),
          const SizedBox(height: 7),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
        ]),
      ),
    ),
  );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.title, required this.subtitle, required this.color, required this.onTap});
  final IconData icon; final String title; final String subtitle; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white, borderRadius: BorderRadius.circular(22), child: InkWell(borderRadius: BorderRadius.circular(22), onTap: onTap, child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
    Container(width: 54, height: 54, decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(17)), child: Icon(icon, color: color, size: 28)),
    const SizedBox(width: 14), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 4), Text(subtitle, style: TextStyle(color: Colors.blueGrey.shade500, fontSize: 12))])),
    const Icon(Icons.chevron_right_rounded, color: Colors.blueGrey),
  ]))));
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random random = Random();
  late LudoEngine game;
  int dice = 0;
  bool rolled = false;
  bool computerBusy = false;
  String message = 'Red starts. Roll a six to leave your base.';

  @override
  void initState() {
    super.initState();
    game = LudoEngine();
  }

  bool get humanTurn => game.currentPlayer == 0;

  void rollDice() {
    if (rolled || computerBusy || game.isFinished || !humanTurn) return;
    _rollCurrentPlayer();
  }

  void _rollCurrentPlayer() {
    if (!mounted || game.isFinished) return;
    final value = random.nextInt(6) + 1;
    final legal = game.legalTokens(value);
    setState(() {
      dice = value;
      rolled = true;
      message = '${names[game.currentPlayer]} rolled a $value.';
    });
    if (legal.isEmpty) {
      Future.delayed(const Duration(milliseconds: 800), () {
        if (!mounted || game.isFinished) return;
        setState(() {
          game.passTurn(value);
          dice = 0;
          rolled = false;
          message = 'No valid move. ${names[game.currentPlayer]} plays next.';
        });
        _scheduleComputer();
      });
    } else if (!humanTurn) {
      Future.delayed(const Duration(milliseconds: 650), _computerMove);
    } else {
      setState(() => message = 'You rolled a $value. Select a token to move.');
    }
  }

  void _computerMove() {
    if (!mounted || !rolled || humanTurn || game.isFinished) return;
    final legal = game.legalTokens(dice);
    if (legal.isEmpty) return;
    var choice = legal.first;
    var best = -999;
    for (final token in legal) {
      final old = game.tokens[game.currentPlayer][token];
      final next = old < 0 ? 0 : old + dice;
      var score = next;
      if (next == LudoEngine.finished) score += 100;
      if (next <= 51) {
        final square = (next + LudoEngine.startOffsets[game.currentPlayer]) % 52;
        if (!LudoEngine.safeSquares.contains(square)) {
          for (var p = 0; p < 4; p++) {
            if (p == game.currentPlayer) continue;
            for (final opponent in game.tokens[p]) {
              if (opponent >= 0 && opponent <= 51 &&
                  (opponent + LudoEngine.startOffsets[p]) % 52 == square) {
                score += 60;
              }
            }
          }
        }
      }
      if (score > best) { best = score; choice = token; }
    }
    _playToken(choice);
  }

  void _playToken(int token) {
    if (!rolled || !game.legalTokens(dice).contains(token)) return;
    final result = game.move(token, dice);
    setState(() {
      dice = 0;
      rolled = false;
      if (result.winner != null) {
        message = '${names[result.winner!]} wins the game!';
      } else if (result.captured) {
        message = '${names[result.player]} captured an opponent! Roll again.';
      } else if (result.reachedHome) {
        message = 'A token reached home! Roll again.';
      } else if (result.extraTurn) {
        message = result.player == 0 ? 'You rolled a six. Your turn again!' : '${names[result.player]} rolled a six. Again!';
      } else {
        message = '${names[game.currentPlayer]}\'s turn.';
      }
    });
    _scheduleComputer();
  }

  void _scheduleComputer() {
    if (!mounted || game.isFinished || humanTurn || computerBusy) return;
    computerBusy = true;
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted || game.isFinished) return;
      computerBusy = false;
      _rollCurrentPlayer();
    });
  }

  void _restart() {
    setState(() {
      game = LudoEngine();
      dice = 0;
      rolled = false;
      computerBusy = false;
      message = 'New game. Red starts!';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('LudoArena', style: TextStyle(fontWeight: FontWeight.w900)), centerTitle: true, backgroundColor: const Color(0xFFF6F5FB)),
    body: SafeArea(child: Column(children: [
      const SizedBox(height: 8),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(4, (i) => _PlayerPill(name: names[i], color: colors[i], active: game.currentPlayer == i, score: game.tokens[i].where((p) => p == LudoEngine.finished).length)))),
      const SizedBox(height: 14),
      Expanded(child: Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.fromLTRB(5, 4, 5, 8), child: AspectRatio(aspectRatio: 1, child: _Board(progress: game.tokens, turn: game.currentPlayer, dice: dice, rolled: rolled, onTokenTap: _playToken))))),
      Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), child: Column(children: [
        Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 12),
        Row(children: [
          Container(width: 68, height: 68, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 14, offset: const Offset(0, 5))]), child: Center(child: dice == 0 ? const Icon(Icons.casino_rounded, size: 38, color: Color(0xFF6757D9)) : Text('$dice', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF6757D9))))),
          const SizedBox(width: 14),
          Expanded(child: FilledButton(onPressed: rolled || computerBusy || !humanTurn || game.isFinished ? null : rollDice, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: const Color(0xFF6757D9), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))), child: Text(game.isFinished ? 'GAME OVER' : rolled ? 'CHOOSE A TOKEN' : computerBusy || !humanTurn ? 'COMPUTER THINKING…' : 'ROLL DICE', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)))),
        ]),
        TextButton(onPressed: _restart, child: const Text('Restart game')),
      ])),
    ])),
  );
}

class _PlayerPill extends StatelessWidget {
  const _PlayerPill({required this.name, required this.color, required this.active, required this.score});
  final String name; final Color color; final bool active; final int score;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: active ? color.withValues(alpha: .15) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: active ? color : Colors.transparent, width: 1.5)), child: Row(children: [CircleAvatar(radius: 6, backgroundColor: color), const SizedBox(width: 5), Text('$name  $score/4', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: color))]));
}

class _Board extends StatelessWidget {
  const _Board({required this.progress, required this.turn, required this.dice, required this.rolled, required this.onTokenTap});
  final List<List<int>> progress; final int turn, dice; final bool rolled; final ValueChanged<int> onTokenTap;
  static const List<Offset> track = [
    Offset(6,1),Offset(6,2),Offset(6,3),Offset(6,4),Offset(6,5),Offset(5,6),Offset(4,6),Offset(3,6),Offset(2,6),Offset(1,6),Offset(0,6),Offset(0,7),Offset(0,8),
    Offset(1,8),Offset(2,8),Offset(3,8),Offset(4,8),Offset(5,8),Offset(6,9),Offset(6,10),Offset(6,11),Offset(6,12),Offset(6,13),Offset(6,14),Offset(7,14),
    Offset(8,14),Offset(8,13),Offset(8,12),Offset(8,11),Offset(8,10),Offset(8,9),Offset(9,8),Offset(10,8),Offset(11,8),Offset(12,8),Offset(13,8),Offset(14,8),
    Offset(14,7),Offset(14,6),Offset(13,6),Offset(12,6),Offset(11,6),Offset(10,6),Offset(9,6),Offset(8,5),Offset(8,4),Offset(8,3),Offset(8,2),Offset(8,1),Offset(8,0),Offset(7,0),Offset(6,0)
  ];
  static const homes = [Offset(2.5,2.5), Offset(11.5,2.5), Offset(11.5,11.5), Offset(2.5,11.5)];
  static const lanes = [
    [Offset(1,7),Offset(2,7),Offset(3,7),Offset(4,7),Offset(5,7)],
    [Offset(7,1),Offset(7,2),Offset(7,3),Offset(7,4),Offset(7,5)],
    [Offset(13,7),Offset(12,7),Offset(11,7),Offset(10,7),Offset(9,7)],
    [Offset(7,13),Offset(7,12),Offset(7,11),Offset(7,10),Offset(7,9)],
  ];
  Offset _position(int player, int token, int p) {
    if (p < 0) {
      final base = homes[player];
      return Offset(base.dx + (token.isEven ? -.55 : .55), base.dy + (token < 2 ? -.55 : .55));
    }
    if (p >= 52 && p <= 56) return lanes[player][p - 52];
    return track[(p + [0,13,26,39][player]) % 52];
  }
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final size = min(constraints.maxWidth, constraints.maxHeight), cell = size / 15;
    return Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 20, offset: const Offset(0, 8))]), child: ClipRRect(borderRadius: BorderRadius.circular(18), child: Stack(children: [
      CustomPaint(size: Size(size,size), painter: _BoardPainter()),
      for (var player=0; player<4; player++)
        for (var token=0; token<4; token++)
          if (progress[player][token] < 57)
            Builder(builder: (context) {
              final pos = _position(player, token, progress[player][token]);
              final canTap = rolled && player == turn && progress[player][token] < 57 && (progress[player][token] >= 0 || dice == 6);
              return Positioned(left: (pos.dx + .12) * cell, top: (pos.dy + .12) * cell, width: cell*.76, height: cell*.76, child: GestureDetector(onTap: canTap ? () => onTokenTap(token) : null, child: Container(decoration: BoxDecoration(color: colors[player], shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 3, offset: const Offset(0,2))]), child: Center(child: Text('${token+1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10))))));
            }),
      Positioned(left: size*.38, top: size*.38, width: size*.24, height: size*.24, child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE8E4F0), width: 2)), child: const Center(child: Icon(Icons.stars_rounded, color: Color(0xFF6757D9), size: 30)))),
    ])));
  });
}

class _BoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 15;
    final fill = Paint()..style = PaintingStyle.fill;
    final line = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..color = const Color(0xFFD7DCE5);

    // Bright four-colour home quadrants with inset playing yards.
    final homes = [
      (Rect.fromLTWH(0, 0, cell * 6, cell * 6), colors[0]),
      (Rect.fromLTWH(cell * 9, 0, cell * 6, cell * 6), colors[1]),
      (Rect.fromLTWH(cell * 9, cell * 9, cell * 6, cell * 6), colors[2]),
      (Rect.fromLTWH(0, cell * 9, cell * 6, cell * 6), colors[3]),
    ];
    for (final home in homes) {
      fill.color = home.$2;
      canvas.drawRect(home.$1, fill);
      fill.color = Colors.white.withValues(alpha: .94);
      final inset = home.$1.deflate(cell * 1.05);
      canvas.drawRRect(RRect.fromRectAndRadius(inset, Radius.circular(cell * .35)), fill);
      fill.color = home.$2.withValues(alpha: .13);
      canvas.drawRRect(RRect.fromRectAndRadius(inset.deflate(cell * .18), Radius.circular(cell * .25)), fill);
    }

    // The complete outer track.
    for (var i = 0; i < _Board.track.length; i++) {
      final p = _Board.track[i];
      final rect = Rect.fromLTWH(p.dx * cell, p.dy * cell, cell, cell);
      fill.color = Colors.white;
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, line);
      if ([0, 13, 26, 39].contains(i)) {
        fill.color = colors[[0, 13, 26, 39].indexOf(i)];
        final center = rect.center;
        canvas.drawCircle(center, cell * .28, fill);
        fill.color = Colors.white;
        canvas.drawCircle(center, cell * .11, fill);
      }
    }

    // Coloured home lanes.
    for (var player = 0; player < 4; player++) {
      for (final p in _Board.lanes[player]) {
        final rect = Rect.fromLTWH(p.dx * cell, p.dy * cell, cell, cell);
        fill.color = colors[player].withValues(alpha: .88);
        canvas.drawRect(rect, fill);
        canvas.drawRect(rect, line);
      }
    }

    // Classic four-way triangular finish in the centre.
    final center = Offset(cell * 7.5, cell * 7.5);
    final triangles = [
      (Offset(cell * 6, cell * 6), Offset(cell * 9, cell * 6), colors[0]),
      (Offset(cell * 9, cell * 6), Offset(cell * 9, cell * 9), colors[1]),
      (Offset(cell * 9, cell * 9), Offset(cell * 6, cell * 9), colors[2]),
      (Offset(cell * 6, cell * 9), Offset(cell * 6, cell * 6), colors[3]),
    ];
    for (final t in triangles) {
      final path = Path()..moveTo(t.$1.dx, t.$1.dy)..lineTo(t.$2.dx, t.$2.dy)..lineTo(center.dx, center.dy)..close();
      fill.color = t.$3;
      canvas.drawPath(path, fill);
      canvas.drawPath(path, line);
    }
    fill.color = Colors.white;
    canvas.drawCircle(center, cell * .20, fill);

    // Fine board grid and crisp outer edge.
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
