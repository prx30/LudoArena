import 'dart:math';
import 'dart:async';
import 'dart:convert';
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
    backgroundColor: const Color(0xFF08265C),
    body: Stack(children: [
      const Positioned.fill(child: CustomPaint(painter: _LobbyBackgroundPainter())),
      SafeArea(child: Column(children: [
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
          child: Column(children: [
            Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(color: const Color(0xFF174A91), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFFFD54A), width: 2)),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
                Text('GUEST PLAYER', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1)),
                SizedBox(height: 3),
                Text('Welcome to your arena', style: TextStyle(color: Color(0xFFB9D7FF), fontSize: 10)),
              ])),
              _TopAction(icon: Icons.settings_rounded, onTap: () => _open(context, const SettingsScreen())),
              const SizedBox(width: 7),
              const _CurrencyChip(icon: Icons.stars_rounded, amount: '0'),
            ]),
            const SizedBox(height: 18),
            const _ArenaHero(),
            const SizedBox(height: 20),
            const Text('PICK YOUR BATTLE', style: TextStyle(color: Color(0xFFFFD54A), fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _LobbyMode(icon: Icons.public_rounded, title: 'ONLINE', subtitle: 'Create or join', tint: const Color(0xFF21C8EF), onTap: () => _open(context, SocialLobbyScreen(matchBuilder: (code, playerId, socket, room) => OnlineGameScreen(code: code, playerId: playerId, socket: socket, room: room))))),
              const SizedBox(width: 9),
              Expanded(child: _LobbyMode(icon: Icons.groups_rounded, title: 'TEAM UP', subtitle: 'Invite players', tint: const Color(0xFF67E4C0), onTap: () => _open(context, SocialLobbyScreen(matchBuilder: (code, playerId, socket, room) => OnlineGameScreen(code: code, playerId: playerId, socket: socket, room: room))))),
              const SizedBox(width: 9),
              Expanded(child: _LobbyMode(icon: Icons.favorite_rounded, title: 'FRIENDS', subtitle: 'Coming soon', tint: const Color(0xFFFF7188), onTap: () => _open(context, SocialLobbyScreen(matchBuilder: (code, playerId, socket, room) => OnlineGameScreen(code: code, playerId: playerId, socket: socket, room: room))))),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _LobbyMode(icon: Icons.smart_toy_rounded, title: 'COMPUTER', subtitle: 'Play now', tint: const Color(0xFFFFD54A), featured: true, onTap: () => _open(context, const GameScreen()))),
              const SizedBox(width: 12),
              Expanded(child: _LobbyMode(icon: Icons.people_alt_rounded, title: 'PASS & PLAY', subtitle: 'Same device', tint: const Color(0xFFFFD54A), featured: true, onTap: () => _open(context, const GameScreen(localMultiplayer: true)))),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _LobbyShortcut(icon: Icons.emoji_events_rounded, title: 'TOURNAMENTS', caption: 'Coming later', onTap: () => _open(context, const RewardsScreen()))),
              const SizedBox(width: 10),
              Expanded(child: _LobbyShortcut(icon: Icons.palette_rounded, title: 'THEMES', caption: 'Customise your board', onTap: () => _open(context, const RewardsScreen()))),
            ]),
            const SizedBox(height: 14),
            const Text('Original LudoArena game • No cash stakes or prizes', style: TextStyle(color: Color(0xFF9ABDEB), fontSize: 10)),
          ]),
        )),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF0B3474), Color(0xFF061B46)]),
            border: Border(top: BorderSide(color: Color(0xFF3F79C2), width: 1)),
          ),
          child: Row(children: [
            _BottomItem(icon: Icons.home_rounded, title: 'HOME', active: true, onTap: () {}),
            _BottomItem(icon: Icons.event_rounded, title: 'EVENTS', onTap: () => _open(context, const RewardsScreen())),
            _BottomItem(icon: Icons.inventory_2_rounded, title: 'ITEMS', onTap: () => _open(context, const RewardsScreen())),
            _BottomItem(icon: Icons.person_add_alt_1_rounded, title: 'SOCIAL', onTap: () => _open(context, SocialLobbyScreen(matchBuilder: (code, playerId, socket, room) => OnlineGameScreen(code: code, playerId: playerId, socket: socket, room: room)))),
          ]),
        ),
      ])),
    ]),
  );
}

class _LobbyBackgroundPainter extends CustomPainter {
  const _LobbyBackgroundPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF06183E), Color(0xFF0B438F), Color(0xFF08245A)]).createShader(rect);
    canvas.drawRect(rect, paint);
    final glow = Paint()..color = const Color(0xFF2B78D5).withValues(alpha: .20);
    for (var i = 0; i < 14; i++) {
      final x = (i * 83.0) % size.width;
      final y = (i * 137.0) % size.height;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(.65);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 46, height: 46), const Radius.circular(9)), glow);
      canvas.restore();
    }
    final grid = Paint()..color = const Color(0xFF78B7FF).withValues(alpha: .07)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (var x = -size.height; x < size.width + size.height; x += 42) {
      canvas.drawLine(Offset(x.toDouble(), 0), Offset(x + size.height, size.height), grid);
    }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArenaHero extends StatelessWidget {
  const _ArenaHero();
  @override
  Widget build(BuildContext context) => Container(
    height: 206,
    width: double.infinity,
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF155AB1), Color(0xFF073477)]),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: const Color(0xFFFFD54A), width: 2),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: Stack(children: [
      Positioned.fill(child: CustomPaint(painter: _HeroBoardPainter())),
      const Positioned(left: 17, top: 15, child: Text('LUDO', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 3, shadows: [Shadow(color: Colors.black54, blurRadius: 5, offset: Offset(2, 3))]))),
      const Positioned(left: 19, top: 51, child: Text('YOUR ARENA. YOUR MOVE.', style: TextStyle(color: Color(0xFFFFDF68), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5))),
      Positioned(right: 14, bottom: 12, child: Transform.rotate(angle: -.18, child: Container(padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 7, offset: Offset(2, 4))]), child: const Icon(Icons.casino_rounded, color: Color(0xFF153B78), size: 38)))),
    ]),
  );
}

class _HeroBoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final board = Rect.fromCenter(center: Offset(w * .53, h * .62), width: w * .48, height: h * .58);
    final p = Paint()..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(board.left, board.top);
    final cellW = board.width / 3, cellH = board.height / 3;
    final cs = [colors[0], colors[1], colors[3], colors[2]];
    final positions = [Offset(0,0), Offset(cellW*2,0), Offset(0,cellH*2), Offset(cellW*2,cellH*2)];
    for (var i=0;i<4;i++) {
      p.color = cs[i];
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(positions[i].dx,positions[i].dy,cellW,cellH), const Radius.circular(8)),p);
      p.color = Colors.white;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(positions[i].dx+cellW*.18,positions[i].dy+cellH*.18,cellW*.64,cellH*.64), const Radius.circular(7)),p);
      p.color = cs[i];
      for (var j=0;j<4;j++) {
        canvas.drawCircle(Offset(positions[i].dx+cellW*(j.isEven ? .34 : .66),positions[i].dy+cellH*(j < 2 ? .34 : .66)),cellW*.07,p);
      }
    }
    p.color = const Color(0xFFEAF4FF);
    canvas.drawRect(Rect.fromLTWH(cellW,cellH,cellW,cellH),p);
    p.color = const Color(0xFFDAE8F7);
    for (var i=0;i<3;i++) {
      canvas.drawRect(Rect.fromLTWH(cellW + i*cellW/3, board.height*.45, cellW/3, cellH*.1),p);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TopAction extends StatelessWidget {
  const _TopAction({required this.icon, required this.onTap});
  final IconData icon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap:onTap,borderRadius:BorderRadius.circular(13),child:Container(width:42,height:42,decoration:BoxDecoration(color:const Color(0xFF174A91),borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xFF5B91D0))),child:Icon(icon,color:Colors.white)));
}
class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({required this.icon,required this.amount});
  final IconData icon; final String amount;
  @override
  Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:9),decoration:BoxDecoration(color:const Color(0xFF061B46),borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xFFFFD54A))),child:Row(children:[Icon(icon,color:const Color(0xFFFFD54A),size:18),const SizedBox(width:5),Text(amount,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))]));
}
class _LobbyMode extends StatelessWidget {
  const _LobbyMode({required this.icon,required this.title,required this.subtitle,required this.tint,required this.onTap,this.featured=false});
  final IconData icon; final String title,subtitle; final Color tint; final VoidCallback onTap; final bool featured;
  @override
  Widget build(BuildContext context)=>Material(color:Colors.transparent,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(17),child:Container(height:featured?112:106,padding:const EdgeInsets.fromLTRB(5,10,5,8),decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:featured?[const Color(0xFFFFD84D),const Color(0xFFFF9E00)]:[const Color(0xFF1763B9),const Color(0xFF0A397A)]),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFFFD54A),width:2),boxShadow:const [BoxShadow(color:Colors.black38,blurRadius:5,offset:Offset(0,4))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:featured?const Color(0xFF17366A):tint,size:34),const SizedBox(height:6),FittedBox(child:Text(title,style:TextStyle(color:featured?const Color(0xFF102B58):Colors.white,fontSize:12,fontWeight:FontWeight.w900,letterSpacing:.5,shadows:featured?[]:const [Shadow(color:Colors.black54,blurRadius:3,offset:Offset(1,2))]))),const SizedBox(height:3),Text(subtitle,style:TextStyle(color:featured?const Color(0xFF624500):const Color(0xFFB8D8FF),fontSize:9,fontWeight:FontWeight.w700))]))));
}
class _LobbyShortcut extends StatelessWidget {
  const _LobbyShortcut({required this.icon,required this.title,required this.caption,required this.onTap});
  final IconData icon; final String title,caption; final VoidCallback onTap;
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(15),child:Container(padding:const EdgeInsets.symmetric(vertical:12,horizontal:8),decoration:BoxDecoration(color:const Color(0xFF0C3978).withValues(alpha:.88),borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFF4C83C5))),child:Row(children:[Icon(icon,color:const Color(0xFFFFD54A),size:25),const SizedBox(width:8),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:10)),Text(caption,style:const TextStyle(color:Color(0xFFB7D7FF),fontSize:9))]))])));
}
class _BottomItem extends StatelessWidget {
  const _BottomItem({required this.icon,required this.title,required this.onTap,this.active=false});
  final IconData icon; final String title; final VoidCallback onTap; final bool active;
  @override
  Widget build(BuildContext context)=>Expanded(child:InkWell(onTap:onTap,child:Container(height:59,decoration:BoxDecoration(color:active?const Color(0xFF1C64B6):Colors.transparent,border:active?const Border(top:BorderSide(color:Color(0xFFFFD54A),width:3)):null),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:active?const Color(0xFFFFD54A):Colors.white,size:23),const SizedBox(height:2),Text(title,style:const TextStyle(color:Colors.white,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.4))]))));
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, this.localMultiplayer = false});
  final bool localMultiplayer;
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
    if (widget.localMultiplayer) message = 'Pass the device to Coral. Roll a six to leave base.';
  }

  bool get humanTurn => widget.localMultiplayer || game.currentPlayer == 0;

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
      message = widget.localMultiplayer ? 'New game. Pass the device to Coral!' : 'New game. Red starts!';
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF071B3D),
    appBar: AppBar(
      title: Text(widget.localMultiplayer ? 'PASS & PLAY' : 'LUDOARENA', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2, fontSize: 16)),
      centerTitle: true,
      backgroundColor: const Color(0xFF0B2A59),
      foregroundColor: Colors.white,
      elevation: 0,
      actions: [IconButton(tooltip: 'Restart match', onPressed: _restart, icon: const Icon(Icons.refresh_rounded))],
    ),
    body: SafeArea(child: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B2F65), Color(0xFF061631)])),
      child: Column(children: [
      const SizedBox(height: 8),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: LayoutBuilder(builder: (context, constraints) {
          final panelWidth = (constraints.maxWidth - 8) / 2;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(4, (i) => SizedBox(
              width: panelWidth,
              child: _PlayerPill(
                name: names[i],
                color: colors[i],
                active: game.currentPlayer == i,
                score: game.tokens[i].where((p) => p == LudoEngine.finished).length,
                playerIndex: i,
              ),
            )),
          );
        }),
      ),
      const SizedBox(height: 14),
      Expanded(child: Center(child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 4, 7, 8),
        child: AspectRatio(aspectRatio: 1, child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFE18A), Color(0xFFB87922)]),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .38), blurRadius: 20, offset: const Offset(0, 9))],
          ),
          child: _Board(progress: game.tokens, turn: game.currentPlayer, dice: dice, rolled: rolled, onTokenTap: _playToken),
        )),
      ))),
      Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), child: Column(children: [
        Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _DiceControl(
              value: dice,
              enabled: !rolled && !computerBusy && humanTurn && !game.isFinished,
              hint: game.isFinished ? 'GAME OVER' : rolled ? 'TAP A HIGHLIGHTED TOKEN' : computerBusy || !humanTurn ? 'COMPUTER TURN' : 'TAP DICE TO ROLL',
              onTap: rollDice,
            ),
          ),
        ]),
        TextButton(onPressed: _restart, child: const Text('Restart game')),
      ])),
    )),
  );
}

class OnlineGameScreen extends StatefulWidget {
  const OnlineGameScreen({super.key, required this.code, required this.playerId, required this.socket, required this.room});
  final String code;
  final String playerId;
  final dynamic socket;
  final Map<String, dynamic> room;
  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen> {
  StreamSubscription<dynamic>? _subscription;
  late List<Map<String, dynamic>> players;
  LudoEngine? game;
  int? dice;
  List<int> legalTokens = [];
  bool busy = false;
  String message = 'The server controls dice rolls and token moves.';
  int? winner;

  @override
  void initState() {
    super.initState();
    players = List<Map<String, dynamic>>.from((widget.room['players'] as List).map((p) => Map<String, dynamic>.from(p as Map)));
    final initialMatch = widget.room['match'];
    if (initialMatch is Map) {
      final state = Map<String, dynamic>.from(initialMatch);
      final tokens = List<List<int>>.from((state['tokens'] as List).map((row) => List<int>.from(row as List)));
      game = LudoEngine(tokens: tokens, currentPlayer: (state['currentPlayer'] as num).toInt());
      game!.winner = state['winner'] as int?;
      dice = state['dice'] as int?;
      legalTokens = List<int>.from(state['legalTokens'] as List? ?? const []);
      winner = game!.winner;
      message = winner != null ? '${players[winner!]['name']} wins the match!' : 'Your match is live. Play your turn.';
    }
    _subscription = (widget.socket as dynamic).listen((dynamic raw) {
      try {
        final data = jsonDecode(raw as String) as Map<String, dynamic>;
        if (data['type'] == 'room_state') {
          final room = Map<String, dynamic>.from(data['room'] as Map);
          final nextPlayers = List<Map<String, dynamic>>.from((room['players'] as List).map((p) => Map<String, dynamic>.from(p as Map)));
          final match = room['match'];
          if (match is Map && mounted) {
            final state = Map<String, dynamic>.from(match);
            final tokens = List<List<int>>.from((state['tokens'] as List).map((row) => List<int>.from(row as List)));
            final nextGame = LudoEngine(tokens: tokens, currentPlayer: (state['currentPlayer'] as num).toInt());
            nextGame.winner = state['winner'] as int?;
            setState(() {
              players = nextPlayers;
              game = nextGame;
              dice = state['dice'] as int?;
              legalTokens = List<int>.from(state['legalTokens'] as List? ?? const []);
              winner = nextGame.winner;
              busy = false;
              message = winner != null
                  ? '${players[winner!]['name']} wins the match!'
                  : dice != null
                      ? legalTokens.isEmpty ? 'No legal move. Pass your turn.' : 'Choose a highlighted token.'
                      : 'Waiting for the server dice roll.';
            });
          }
        } else if (data['type'] == 'error' && mounted) {
          setState(() { busy = false; message = data['error'] as String? ?? 'The action failed.'; });
        }
      } catch (_) {
        if (mounted) setState(() { busy = false; message = 'Received an invalid game update.'; });
      }
    }, onError: (_) {
      if (mounted) setState(() { busy = false; message = 'Connection interrupted. Reconnect to continue this match.'; });
    }, onDone: () {
      if (mounted) setState(() { busy = false; message = 'Disconnected from the match.'; });
    });
  }

  void _send(String type, [int? token]) {
    if (busy || winner != null) return;
    final payload = <String, dynamic>{'type': type};
    if (token != null) payload['token'] = token;
    setState(() { busy = true; message = 'Sending action to the game server…'; });
    (widget.socket as dynamic).add(jsonEncode(payload));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    widget.socket.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = game?.currentPlayer ?? 0;
    final currentName = current < players.length ? players[current]['name'] as String : 'Player';
    return Scaffold(
      backgroundColor: const Color(0xFF071B3D),
      appBar: AppBar(
        title: Text('ONLINE MATCH • ${widget.code}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: .6)),
        backgroundColor: const Color(0xFF0B2A59),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(child: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B2F65), Color(0xFF061631)])),
        child: Column(children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8, runSpacing: 8,
            children: List.generate(players.length, (i) => SizedBox(
              width: (MediaQuery.sizeOf(context).width - 32) / 2,
              child: _PlayerPill(
                name: players[i]['name'] as String,
                color: colors[i],
                active: current == i,
                score: game?.tokens[i].where((p) => p == LudoEngine.finished).length ?? 0,
                playerIndex: i,
              ),
            )),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: game == null
              ? const Center(child: CircularProgressIndicator())
              : Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(5, 4, 5, 8),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFE18A), Color(0xFFB87922)]),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .38), blurRadius: 20, offset: const Offset(0, 9))],
                        ),
                        child: _Board(
                          progress: game!.tokens,
                          turn: current,
                          dice: dice ?? 0,
                          rolled: dice != null,
                          legalTokens: legalTokens,
                          onTokenTap: (token) => _send('move', token),
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
          child: Column(children: [
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            const SizedBox(height: 8),
            _DiceControl(
              value: dice ?? 0,
              enabled: !busy && winner == null && game != null &&
                  players[current]['id'] == widget.playerId && dice == null,
              hint: winner != null ? 'MATCH FINISHED'
                  : busy ? 'WAITING FOR SERVER'
                  : dice != null ? (legalTokens.isEmpty ? 'NO MOVE • PASS TURN' : 'TAP A HIGHLIGHTED TOKEN')
                  : players[current]['id'] == widget.playerId ? 'TAP DICE TO ROLL' : 'WAITING FOR ${currentName.toUpperCase()}',
              onTap: () => _send('roll'),
            ),
            if (dice != null && legalTokens.isEmpty && winner == null && game != null && players[current]['id'] == widget.playerId)
              TextButton(onPressed: busy ? null : () => _send('pass'), child: const Text('PASS TURN')),
          ]),
        ),
      ])),
      )),
    );
  }
}

class _DiceControl extends StatelessWidget {
  const _DiceControl({required this.value, required this.enabled, required this.hint, required this.onTap});
  final int value;
  final bool enabled;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        constraints: const BoxConstraints(minHeight: 76),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: enabled
                ? const [Color(0xFFFFFDF5), Color(0xFFFFD76A)]
                : const [Color(0xFFF5F6FA), Color(0xFFDDE3EF)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: enabled ? const Color(0xFFE8A923) : const Color(0xFFB8C2D3), width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .12), blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: enabled ? 1.0 : .96,
              duration: const Duration(milliseconds: 160),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [BoxShadow(color: Color(0x332B3450), blurRadius: 7, offset: Offset(0, 3))],
                ),
                child: Center(
                  child: value == 0
                      ? const Icon(Icons.casino_rounded, size: 37, color: Color(0xFF193B70))
                      : Text('$value', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF193B70))),
                ),
              ),
            ),
            const SizedBox(width: 13),
            Flexible(
              child: Text(
                hint,
                maxLines: 2,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: .65, color: Color(0xFF17345F)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PlayerPill extends StatelessWidget {
  const _PlayerPill({
    required this.name,
    required this.color,
    required this.active,
    required this.score,
    required this.playerIndex,
  });
  final String name;
  final Color color;
  final bool active;
  final int score;
  final int playerIndex;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: active
            ? [color.withValues(alpha: .18), color.withValues(alpha: .07)]
            : [Colors.white, const Color(0xFFF8F9FC)],
      ),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: active ? color : const Color(0xFFE8EAF0), width: active ? 1.8 : 1),
      boxShadow: active
          ? [BoxShadow(color: color.withValues(alpha: .12), blurRadius: 9, offset: const Offset(0, 3))]
          : const [],
    ),
    child: Row(children: [
      CircleAvatar(
        radius: 16,
        backgroundColor: color,
        child: Icon(
          [Icons.person_rounded, Icons.face_rounded, Icons.star_rounded, Icons.sports_esports_rounded][playerIndex],
          color: Colors.white,
          size: 18,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(active ? 'YOUR TURN' : 'TOKENS HOME: $score/4',
            maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 8, letterSpacing: .35, fontWeight: FontWeight.w800, color: Color(0xFF74798A))),
        ],
      )),
      if (active) Icon(Icons.circle, size: 8, color: color),
    ]),
  );
}

class _Board extends StatelessWidget {
  const _Board({required this.progress, required this.turn, required this.dice, required this.rolled, required this.onTokenTap, this.legalTokens});
  final List<List<int>> progress; final int turn, dice; final bool rolled; final ValueChanged<int> onTokenTap; final List<int>? legalTokens;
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
              final canTap = rolled && player == turn && progress[player][token] < 57 && (legalTokens?.contains(token) ?? (progress[player][token] >= 0 || dice == 6));
              return AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeInOutCubic,
                left: (pos.dx + .12) * cell,
                top: (pos.dy + .12) * cell,
                width: cell * .76,
                height: cell * .76,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: canTap ? () => onTokenTap(token) : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(-.35, -.42),
                        radius: .95,
                        colors: [
                          Color.lerp(colors[player], Colors.white, .34)!,
                          colors[player],
                          Color.lerp(colors[player], Colors.black, .22)!,
                        ],
                        stops: const [0, .58, 1],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: canTap ? const Color(0xFFFFE36A) : Colors.white,
                        width: canTap ? 3 : 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors[player].withValues(alpha: canTap ? .42 : .22),
                          blurRadius: canTap ? 9 : 4,
                          spreadRadius: canTap ? 1 : 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text('${token + 1}', style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 10,
                      )),
                    ),
                  ),
                ),
              );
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
      } else if ([8, 21, 34, 47].contains(i)) {
        final center = rect.center;
        final star = Path();
        for (var point = 0; point < 10; point++) {
          final radius = point.isEven ? cell * .34 : cell * .15;
          final angle = -pi / 2 + point * pi / 5;
          final offset = Offset(
            center.dx + radius * cos(angle),
            center.dy + radius * sin(angle),
          );
          if (point == 0) {
            star.moveTo(offset.dx, offset.dy);
          } else {
            star.lineTo(offset.dx, offset.dy);
          }
        }
        star.close();
        fill.color = const Color(0xFFFFD45C);
        canvas.drawPath(star, fill);
        canvas.drawPath(star, Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0xFFB88718));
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
