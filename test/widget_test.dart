import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_arena/main.dart';

void main() {
  testWidgets('LudoArena home screen renders the game modes and navigation', (tester) async {
    await tester.view.setPhysicalSize(const Size(430, 932));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LudoArenaApp());

    expect(find.text('PICK YOUR BATTLE'), findsOneWidget);
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('TEAM UP'), findsOneWidget);
    expect(find.text('FRIENDS'), findsOneWidget);
    expect(find.text('COMPUTER'), findsOneWidget);
    expect(find.text('PASS & PLAY'), findsOneWidget);
    expect(find.text('HOME'), findsOneWidget);
    expect(find.text('EVENTS'), findsOneWidget);
    expect(find.text('ITEMS'), findsOneWidget);
    expect(find.text('SOCIAL'), findsOneWidget);
  });

  testWidgets('game screen shows four player panels and dice controls', (tester) async {
    await tester.view.setPhysicalSize(const Size(430, 932));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const LudoArenaApp());
    await tester.tap(find.text('COMPUTER'));
    await tester.pumpAndSettle();

    expect(find.text('Coral'), findsOneWidget);
    expect(find.text('Jade'), findsOneWidget);
    expect(find.text('Sun'), findsOneWidget);
    expect(find.text('Sky'), findsOneWidget);
    expect(find.text('ROLL DICE'), findsOneWidget);
  });
}
