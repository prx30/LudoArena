import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/multiplayer_service.dart';

const arenaPurple = Color(0xFF6757D9);
const arenaInk = Color(0xFF24213A);
const arenaMuted = Color(0xFF77738B);

class SocialLobbyScreen extends StatefulWidget {
  const SocialLobbyScreen({super.key, required this.matchBuilder});
  final Widget Function(String code, String playerId, dynamic socket, Map<String, dynamic> room) matchBuilder;
  @override
  State<SocialLobbyScreen> createState() => _SocialLobbyScreenState();
}

class _SocialLobbyScreenState extends State<SocialLobbyScreen> {
  final _name = TextEditingController(text: 'Player');
  final _code = TextEditingController();
  final _service = MultiplayerService();
  StreamSubscription<dynamic>? _subscription;
  dynamic _socket;
  Map<String, dynamic>? _room;
  String? _playerId;
  String? _error;
  bool _busy = false;
  bool _didOpenMatch = false;

  @override
  void dispose() {
    _subscription?.cancel();
    _socket?.close();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    await _run(() async {
      final result = await _service.createRoom(_name.text.trim());
      await _enterRoom(result);
    });
  }

  Future<void> _join() async {
    await _run(() async {
      final result = await _service.joinRoom(_code.text.trim(), _name.text.trim());
      await _enterRoom(result);
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() { _busy = true; _error = null; });
    try { await action(); }
    catch (e) { if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _enterRoom(Map<String, dynamic> result) async {
    _playerId = result['playerId'] as String?;
    _room = Map<String, dynamic>.from(result['room'] as Map);
    if (_playerId == null || _room == null) throw Exception('The server returned an incomplete room response.');
    _socket = await _service.connect(_room!['code'] as String, _playerId!);
    _subscription = (_socket as dynamic).listen((dynamic message) {
      try {
        final data = jsonDecode(message as String) as Map<String, dynamic>;
        if (data['type'] == 'room_state' && mounted) {
          final nextRoom = Map<String, dynamic>.from(data['room'] as Map);
          setState(() => _room = nextRoom);
          if (nextRoom['status'] == 'playing' && !_didOpenMatch && _playerId != null) {
            _didOpenMatch = true;
            final activeSocket = _socket;
            final activePlayerId = _playerId!;
            _subscription?.cancel();
            _socket = null;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => widget.matchBuilder(
                  nextRoom['code'] as String,
                  activePlayerId,
                  activeSocket,
                  nextRoom,
                ),
              ));
            });
          }
        } else if (data['type'] == 'error' && mounted) {
          setState(() => _error = data['error'] as String? ?? 'Game action failed.');
        }
      } catch (_) {}
    }, onError: (Object error) {
      if (mounted) setState(() => _error = 'Live connection interrupted. Check your internet connection.');
    }, onDone: () {
      if (mounted && _room != null) setState(() => _error = 'Disconnected from the room. Reopen the room to reconnect.');
    });
    if (mounted) setState(() {});
  }

  void _sendAction(String type, [int? token]) {
    if (_socket == null) return;
    final payload = <String, dynamic>{'type': type};
    if (token != null) payload['token'] = token;
    (_socket as dynamic).add(jsonEncode(payload));
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Play with friends')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF155AB1), Color(0xFF073477)]), borderRadius: BorderRadius.circular(24)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.groups_rounded, color: Colors.white, size: 38),
          SizedBox(height: 14),
          Text('Create a room. Invite your people.', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          SizedBox(height: 7),
          Text('Room codes work across devices. Up to four players can join a room.', style: TextStyle(color: Colors.white, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 18),
      TextField(controller: _name, maxLength: 18, decoration: const InputDecoration(labelText: 'Your player name', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
      const SizedBox(height: 8),
      if (_room == null) ...[
        SizedBox(height: 52, child: FilledButton.icon(onPressed: _busy ? null : _create, icon: const Icon(Icons.add_circle_outline), label: Text(_busy ? 'PLEASE WAIT…' : 'CREATE PRIVATE ROOM'))),
        const SizedBox(height: 18),
        const Center(child: Text('OR JOIN A FRIEND', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w900, color: arenaMuted))),
        const SizedBox(height: 10),
        TextField(controller: _code, textCapitalization: TextCapitalization.characters, maxLength: 6, decoration: const InputDecoration(labelText: '6-character room code', prefixIcon: Icon(Icons.meeting_room_outlined), border: OutlineInputBorder())),
        SizedBox(height: 50, child: OutlinedButton.icon(onPressed: _busy ? null : _join, icon: const Icon(Icons.login_rounded), label: const Text('JOIN ROOM'))),
      ] else ...[
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: const Color(0xFFEDEBFA), borderRadius: BorderRadius.circular(18)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('YOUR ROOM CODE', style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w900, color: arenaMuted)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(child: Text(_room!['code'] as String, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 5, color: arenaPurple))),
              IconButton(onPressed: () { Clipboard.setData(ClipboardData(text: _room!['code'] as String)); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Room code copied. Send it to your friends.'))); }, icon: const Icon(Icons.copy_rounded)),
            ]),
            const Text('Waiting for friends to join…', style: TextStyle(color: arenaMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 14),
        Text('PLAYERS  ' + (_room!['players'] as List).length.toString() + '/4', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1, color: arenaInk)),
        const SizedBox(height: 8),
        ...((_room!['players'] as List).map((raw) {
          final player = Map<String, dynamic>.from(raw as Map);
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: Row(children: [
              const CircleAvatar(backgroundColor: Color(0xFFEDEBFA), child: Icon(Icons.person, color: arenaPurple)),
              const SizedBox(width: 11),
              Expanded(child: Text(player['name'] as String, style: const TextStyle(fontWeight: FontWeight.w800))),
              Icon(Icons.circle, size: 9, color: player['connected'] == true ? Colors.green : Colors.orange),
              const SizedBox(width: 6),
              Text(player['connected'] == true ? 'CONNECTED' : 'JOINED', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: arenaMuted)),
            ]),
          );
        })),
        const SizedBox(height: 12),
        if (_room!['status'] == 'waiting') ...[
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: (_room!['players'] as List).where((p) => (p as Map)['connected'] == true).length >= 2 &&
                      (_room!['players'] as List).any((p) => (p as Map)['id'] == _playerId && p['isHost'] == true)
                  ? () => _sendAction('start_game')
                  : null,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('START ONLINE MATCH'),
            ),
          ),
          const SizedBox(height: 6),
          const _InfoNote(text: 'The room host can start when at least two players have joined.'),
        ] else if (_room!['match'] is Map) ...[
          _OnlineMatchControls(
            match: Map<String, dynamic>.from(_room!['match'] as Map),
            players: List<Map<String, dynamic>>.from((_room!['players'] as List).map((p) => Map<String, dynamic>.from(p as Map))),
            playerId: _playerId!,
            onAction: _sendAction,
          ),
        ],
        TextButton.icon(onPressed: () { _subscription?.cancel(); _socket?.close(); setState(() { _room = null; _playerId = null; _error = null; }); }, icon: const Icon(Icons.exit_to_app), label: const Text('Leave room')),
      ],
      if (_error != null) ...[
        const SizedBox(height: 12),
        _InfoNote(text: _error!),
      ],
      const SizedBox(height: 16),
      const Text('LudoArena online rooms • No cash stakes or prizes', textAlign: TextAlign.center, style: TextStyle(color: arenaMuted, fontSize: 11)),
    ]),
  );
}

class _OnlineMatchControls extends StatelessWidget {
  const _OnlineMatchControls({
    required this.match,
    required this.players,
    required this.playerId,
    required this.onAction,
  });
  final Map<String, dynamic> match;
  final List<Map<String, dynamic>> players;
  final String playerId;
  final void Function(String, [int?]) onAction;

  @override
  Widget build(BuildContext context) {
    final current = (match['currentPlayer'] as num?)?.toInt() ?? 0;
    final player = current < players.length ? players[current] : <String, dynamic>{};
    final myTurn = player['id'] == playerId;
    final dice = match['dice'] as int?;
    final legal = List<int>.from(match['legalTokens'] as List? ?? const []);
    final winner = match['winner'] as int?;
    final tokens = List<List<dynamic>>.from((match['tokens'] as List).map((row) => List<dynamic>.from(row as List)));
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFBBD4FA)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(winner == null ? 'ONLINE MATCH • TURN ${match['turnNumber']}' : 'MATCH FINISHED',
          style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: .7, color: arenaInk)),
        const SizedBox(height: 6),
        Text(winner != null
            ? '${players[winner]['name']} won the match!'
            : myTurn ? 'It is your turn, ${player['name']}.' : 'Waiting for ${player['name']} to play.',
          style: const TextStyle(fontWeight: FontWeight.w700, color: arenaPurple)),
        const SizedBox(height: 12),
        Row(children: [
          const Icon(Icons.casino_rounded, color: arenaPurple, size: 28),
          const SizedBox(width: 8),
          Text(dice == null ? 'Dice ready' : 'Dice: $dice',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: arenaInk)),
        ]),
        if (winner == null && myTurn && dice == null)
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: () => onAction('roll'),
            child: const Text('ROLL DICE ON SERVER'),
          )),
        if (winner == null && myTurn && dice != null && legal.isEmpty)
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: () => onAction('pass'),
            child: const Text('NO LEGAL MOVE • PASS TURN'),
          )),
        if (winner == null && myTurn && legal.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Choose one of your tokens:', style: TextStyle(fontWeight: FontWeight.w800)),
          Wrap(spacing: 8, children: legal.map((token) => OutlinedButton(
            onPressed: () => onAction('move', token),
            child: Text('TOKEN ${token + 1}'),
          )).toList()),
        ],
        const SizedBox(height: 8),
        for (var i = 0; i < players.length; i++)
          Text('${players[i]['name']}: ${tokens[i].where((value) => value == 57).length}/4 home',
            style: const TextStyle(fontSize: 12, color: arenaMuted)),
        const SizedBox(height: 4),
        const Text('Dice rolls and moves are validated by the game server.',
          style: TextStyle(fontSize: 11, color: arenaMuted)),
      ]),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Player profile')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
        child: Column(children: [
          const CircleAvatar(radius: 42, backgroundColor: Color(0xFFEAE6FF), child: Icon(Icons.person_rounded, color: arenaPurple, size: 48)),
          const SizedBox(height: 12),
          const Text('Guest Player', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: arenaInk)),
          const SizedBox(height: 4),
          Text('Local profile • Account system coming later', style: TextStyle(color: arenaMuted, fontSize: 12)),
          const SizedBox(height: 20),
          const Row(children: [
            Expanded(child: _ProfileStat(value: '0', label: 'Games')),
            Expanded(child: _ProfileStat(value: '0', label: 'Wins')),
            Expanded(child: _ProfileStat(value: '1', label: 'Level')),
          ]),
        ]),
      ),
      const SizedBox(height: 18),
      const _InfoNote(text: 'Your profile is currently a visual preview. Sign-in, cloud saves, friends lists and synced statistics will be added with the account backend.'),
    ]),
  );
}

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rewards & themes')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFFB84D), Color(0xFFFF8C68)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Row(children: [
          Icon(Icons.stars_rounded, color: Colors.white, size: 44),
          SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Arena points', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
            Text('0', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
            Text('Cosmetic rewards preview', style: TextStyle(color: Colors.white)),
          ])),
        ]),
      ),
      const SizedBox(height: 22),
      const Text('BOARD THEMES', style: TextStyle(fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w900, color: arenaMuted)),
      const SizedBox(height: 12),
      const Row(children: [
        Expanded(child: _ThemePreview(name: 'Royal purple', colors: [Color(0xFF6757D9), Color(0xFFB6A9FF)], selected: true)),
        SizedBox(width: 12),
        Expanded(child: _ThemePreview(name: 'Ocean blue', colors: [Color(0xFF2879C7), Color(0xFF9BD8F5)])),
      ]),
      const SizedBox(height: 12),
      const Row(children: [
        Expanded(child: _ThemePreview(name: 'Forest green', colors: [Color(0xFF16865D), Color(0xFF9AD7A8)])),
        SizedBox(width: 12),
        Expanded(child: _ThemePreview(name: 'Sunset', colors: [Color(0xFFEF765C), Color(0xFFFFC56C)])),
      ]),
      const SizedBox(height: 18),
      const _InfoNote(text: 'Points, daily rewards and unlockable themes are design previews only. There are no purchases, cash prizes or redeemable rewards in this build.'),
    ]),
  );
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  bool sound = true;
  bool vibration = true;
  bool showHints = true;
  String language = 'English';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('GAME PREFERENCES', style: TextStyle(fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w900, color: arenaMuted)),
      const SizedBox(height: 10),
      _SettingSwitch(icon: Icons.volume_up_rounded, title: 'Sound effects', value: sound, onChanged: (v) => setState(() => sound = v)),
      _SettingSwitch(icon: Icons.vibration_rounded, title: 'Vibration', value: vibration, onChanged: (v) => setState(() => vibration = v)),
      _SettingSwitch(icon: Icons.lightbulb_outline_rounded, title: 'Game hints', value: showHints, onChanged: (v) => setState(() => showHints = v)),
      const SizedBox(height: 22),
      const Text('LANGUAGE', style: TextStyle(fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w900, color: arenaMuted)),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: language, isExpanded: true,
          items: const ['English', 'हिन्दी'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) => setState(() => language = v ?? language),
        )),
      ),
      const SizedBox(height: 22),
      const _InfoNote(text: 'Sound, vibration and language selections are currently screen-level preferences. Full game-wide persistence and translations will follow.'),
      const SizedBox(height: 24),
      const Center(child: Text('LudoArena • Original casual board game', style: TextStyle(color: arenaMuted, fontSize: 12))),
    ]),
  );
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: const Color(0xFFEDEBFA), borderRadius: BorderRadius.circular(16)),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.info_outline_rounded, color: arenaPurple, size: 19),
      const SizedBox(width: 10),
      Expanded(child: Text(text, style: const TextStyle(color: Color(0xFF59546F), fontSize: 12, height: 1.4))),
    ]),
  );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final String value, label;
  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: arenaPurple)),
    Text(label, style: const TextStyle(fontSize: 11, color: arenaMuted)),
  ]);
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.name, required this.colors, this.selected = false});
  final String name;
  final List<Color> colors;
  final bool selected;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: selected ? arenaPurple : Colors.transparent, width: 2)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(height: 62, decoration: BoxDecoration(gradient: LinearGradient(colors: colors), borderRadius: BorderRadius.circular(12)), child: const Center(child: Icon(Icons.casino_rounded, color: Colors.white, size: 30))),
      const SizedBox(height: 9),
      Text(name, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      if (selected) const Text('CURRENT', style: TextStyle(fontSize: 9, color: arenaPurple, fontWeight: FontWeight.w900, letterSpacing: .7)),
    ]),
  );
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({required this.icon, required this.title, required this.value, required this.onChanged});
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
    child: Row(children: [
      Icon(icon, color: arenaPurple),
      const SizedBox(width: 12),
      Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
      Switch(value: value, onChanged: onChanged, activeThumbColor: arenaPurple),
    ]),
  );
}
