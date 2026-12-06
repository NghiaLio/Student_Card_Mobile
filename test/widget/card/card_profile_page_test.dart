import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_profile_page.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';

void main() {
  Future<void> pumpProfile(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.cardProfile,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.cardProfile,
          builder: (context, state) => const CardProfilePage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('CardProfilePage renders fixed info, fields, PIN and footer', (
    tester,
  ) async {
    await pumpProfile(tester);
    expect(find.text(CardStrings.editProfileTitle), findsOneWidget);
    expect(find.text(CardStrings.profileSubtitle), findsOneWidget);
    expect(find.text(CardStrings.cardName), findsOneWidget);
    expect(find.text(CardStrings.profileFixedMeta), findsOneWidget);
    expect(find.text(CardStrings.profileFixedLabel), findsOneWidget);
    expect(find.text(CardStrings.profileEmailLabel), findsOneWidget);
    expect(find.text(CardStrings.profileClassLabel), findsOneWidget);
    expect(find.text(CardStrings.profileMajorLabel), findsOneWidget);
    expect(find.text(CardStrings.photoPinTitle), findsOneWidget);
    expect(find.text(CardStrings.profilePinNote), findsOneWidget);
    expect(find.text(CardStrings.profileCancel), findsOneWidget);
    expect(find.text(CardStrings.profileSave), findsOneWidget);
    expect(
      find.text(CardStrings.profileEmailValue),
      findsOneWidget,
    );
    expect(find.text(CardStrings.profileClassValue), findsOneWidget);
    expect(find.text(CardStrings.profileMajorValue), findsOneWidget);
  });

  testWidgets('CardProfilePage edits profile fields and PIN', (tester) async {
    await pumpProfile(tester);
    await tester.enterText(
      find.byKey(const ValueKey<String>(CardKeys.profileEmailInput)),
      'newmail@school.edu.vn',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>(CardKeys.profileClassInput)),
      'KTPM2026B',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>(CardKeys.profileMajorInput)),
      'Kỹ thuật máy tính',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>(CardKeys.profilePinInput)),
      '123456',
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    TextField fieldByKey(Key key) => tester.widget<TextField>(
      find.descendant(of: find.byKey(key), matching: find.byType(TextField)),
    );
    expect(
      fieldByKey(const ValueKey<String>(CardKeys.profileEmailInput))
          .controller
          ?.text,
      'newmail@school.edu.vn',
    );
    expect(
      fieldByKey(const ValueKey<String>(CardKeys.profileClassInput))
          .controller
          ?.text,
      'KTPM2026B',
    );
    expect(
      fieldByKey(const ValueKey<String>(CardKeys.profileMajorInput))
          .controller
          ?.text,
      'Kỹ thuật máy tính',
    );
  });
}
