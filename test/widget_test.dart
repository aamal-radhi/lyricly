import 'package:flutter_test/flutter_test.dart';
import 'package:lyricly/main.dart';

void main() {
  testWidgets('Lyricly app renders home screen', (tester) async {
    await tester.pumpWidget(const LyriclyApp());
    await tester.pumpAndSettle();

    expect(find.text('Lyricly'), findsOneWidget);
    expect(find.text('Trending Today'), findsOneWidget);
    expect(find.text('Open Lyrics'), findsOneWidget);
  });
}
