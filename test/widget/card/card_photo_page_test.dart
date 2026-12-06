import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/features/card/analytics/card_keys.dart';
import 'package:student_card_mobile/features/card/presentation/pages/card_photo_page.dart';
import 'package:student_card_mobile/features/card/strings/card_strings.dart';
import 'package:student_card_mobile/routes/app_routes.dart';
import 'package:student_card_mobile/shared/components/components.dart';

void main() {
  Future<void> pumpPhoto(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: AppRoutes.cardPhoto,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.cardPhoto,
          builder: (context, state) => const CardPhotoPage(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('CardPhotoPage renders preview, badge, PIN field and footer', (
    tester,
  ) async {
    await pumpPhoto(tester);
    expect(find.text(CardStrings.photoTitle), findsOneWidget);
    expect(find.text(CardStrings.photoSubtitle), findsOneWidget);
    expect(find.text(CardStrings.photoCurrentLabel), findsOneWidget);
    expect(find.text(CardStrings.photoSizeBadge), findsOneWidget);
    expect(find.text(CardStrings.photoDimensions), findsOneWidget);
    expect(find.text(CardStrings.photoPickAction), findsOneWidget);
    expect(find.text(CardStrings.photoNote), findsOneWidget);
    expect(find.text(CardStrings.photoPinTitle), findsOneWidget);
    expect(find.text(CardStrings.photoPinNote), findsOneWidget);
    expect(find.text(CardStrings.photoDelete), findsOneWidget);
    expect(find.text(CardStrings.photoUpdate), findsOneWidget);
    expect(find.byType(AppBadge), findsOneWidget);
    expect(find.byType(AppTextField), findsOneWidget);
  });

  testWidgets('CardPhotoPage accepts 6-digit PIN input', (tester) async {
    await pumpPhoto(tester);
    final pinField = find.byKey(
      const ValueKey<String>(CardKeys.photoPinInput),
    );
    await tester.enterText(pinField, '123456');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey<String>(CardKeys.photoPickButton)),
      findsOneWidget,
    );
  });
}
