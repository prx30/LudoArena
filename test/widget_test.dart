import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_arena/main.dart';

void main() {
  testWidgets('LudoArena home screen renders', (tester) async {
    await tester.pumpWidget(const LudoArenaApp());
    expect(find.text('LudoArena'), findsOneWidget);
    expect(find.text('Play vs Computer'), findsOneWidget);
    expect(find.text('Local Pass & Play'), findsOneWidget);
  });
}
