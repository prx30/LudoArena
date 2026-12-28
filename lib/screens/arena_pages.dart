import 'package:flutter/material.dart';

const arenaPurple = Color(0xFF6757D9);
const arenaInk = Color(0xFF24213A);
const arenaMuted = Color(0xFF77738B);

class SocialLobbyScreen extends StatelessWidget {
  const SocialLobbyScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Play with friends')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF6757D9), Color(0xFF9874E8)]),
          borderRadius: BorderRadius.circular(26),
        ),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.groups_rounded, color: Colors.white, size: 38),
          SizedBox(height: 18),
          Text('Your next match starts here', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          SizedBox(height: 7),
          Text('Invite friends and play together. Online rooms are being prepared for a future update.', style: TextStyle(color: Colors.white, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 20),
      _LobbyTile(icon: Icons.add_circle_rounded, title: 'Create a private room', subtitle: 'Room creation will be enabled with online multiplayer.', status: 'COMING SOON'),
      const SizedBox(height: 12),
      _LobbyTile(icon: Icons.meeting_room_rounded, title: 'Join with room code', subtitle: 'Enter a friend’s invite code when rooms are available.', status: 'COMING SOON'),
      const SizedBox(height: 12),
      _LobbyTile(icon: Icons.public_rounded, title: 'Quick online match', subtitle: 'Matchmaking is planned for a later release.', status: 'COMING SOON'),
      const SizedBox(height: 22),
      const _InfoNote(text: 'This version does not connect players over the internet yet. No room or invite code is generated at this stage.'),
    ]),
  );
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

class _LobbyTile extends StatelessWidget {
  const _LobbyTile({required this.icon, required this.title, required this.subtitle, required this.status});
  final IconData icon;
  final String title, subtitle, status;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
    child: Row(children: [
      Container(width: 48, height: 48, decoration: BoxDecoration(color: arenaPurple.withValues(alpha: .10), borderRadius: BorderRadius.circular(15)), child: Icon(icon, color: arenaPurple)),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: arenaInk)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: arenaMuted, fontSize: 12, height: 1.3)),
        const SizedBox(height: 7),
        Text(status, style: const TextStyle(color: arenaPurple, fontSize: 10, letterSpacing: .8, fontWeight: FontWeight.w900)),
      ])),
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
