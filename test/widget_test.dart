import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_arena/main.dart';

void main() {
  testWidgets('LudoArena home screen renders the new navigation', (tester) async {
    await tester.pumpWidget(const LudoArenaApp());

    expect(find.text('LUDOARENA'), findsOneWidget);
    expect(find.text('Play vs Computer'), findsOneWidget);
    expect(find.text('Local Pass & Play'), findsOneWidget);
    expect(find.text('Online & Friends'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Rewards'), findsOneWidget);
    expect(find.text('Settings'), findsWidgets);
  });
}
