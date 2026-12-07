import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:post_reader/main.dart';

void main() {
  testWidgets('Post list screen shows the app title', (tester) async {
    // In widget tests every HTTP request returns 400, so the screen ends up
    // in the error state. We only pump one frame (no pumpAndSettle) and
    // check the AppBar title, so the test does not depend on the network.
    await tester.pumpWidget(const MaterialApp(home: PostListScreen()));
    await tester.pump();

    expect(find.text('Post Reader'), findsOneWidget);
  });
}
