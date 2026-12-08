import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vetri_tn_super_app/data.dart';
import 'package:vetri_tn_super_app/main.dart';
import 'package:vetri_tn_super_app/tabs.dart';

void main() {
  setUp(() {
    st.tamil = false;
    st.dark = false;
    st.offline = false;
    st.scale = 1.0;
    tabIdx.value = 0;
  });

  testWidgets('Smoke test: login screen renders and toggles language', (tester) async {
    await tester.pumpWidget(const Root());
    expect(find.text('Welcome to\nVetri Tamil Nadu'), findsOneWidget);
    expect(find.text('DigiLocker'), findsOneWidget);

    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(find.text('வரவேற்கிறோம்\nவெற்றி தமிழ்நாடு'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('NavBar keeps full pill height, clears bottom inset, and updates on language switch', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ListenableBuilder(
        listenable: st,
        builder: (c, _) => MaterialApp(
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(st.scale)),
            child: w!,
          ),
          home: const Shell(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final navRect = tester.getRect(find.byType(NavBar));
    expect(navRect.height, 64);
    // NavBar must sit cleanly above the 48dp Android bottom navigation bar.
    expect(640 - navRect.bottom, greaterThanOrEqualTo(48));

    // Active pill stretches to fill the inner height of the 64px NavBar (>= 48px).
    final pills = find.descendant(of: find.byType(NavBar), matching: find.byType(AnimatedContainer));
    expect(pills, findsNWidgets(4));
    expect(tester.getSize(pills.at(0)).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(pills.at(3)).height, greaterThanOrEqualTo(48));

    // All 4 labels are visible; tapping Profile switches tab.
    for (final label in ['Home', 'Services', 'Track', 'Profile']) {
      expect(find.descendant(of: find.byType(NavBar), matching: find.text(label)), findsOneWidget);
    }
    await tester.tap(find.descendant(of: find.byType(NavBar), matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(tabIdx.value, 3);

    // Toggling language on Profile tab immediately updates NavBar labels at 1.2x scale.
    st.change(() {
      st.tamil = true;
      st.scale = 1.2;
    });
    await tester.pumpAndSettle();
    for (final label in ['முகப்பு', 'சேவைகள்', 'நிலை', 'சுயவிவரம்']) {
      expect(find.descendant(of: find.byType(NavBar), matching: find.text(label)), findsOneWidget);
    }
  });
}
