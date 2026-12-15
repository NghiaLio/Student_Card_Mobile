import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:student_card_mobile/core/theme/app_theme.dart';
import 'package:student_card_mobile/shared/components/components.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('AppButton variants render label', (tester) async {
    await tester.pumpWidget(
      wrap(
        Column(
          children: <Widget>[
            const AppButton(label: 'Đăng nhập'),
            const AppButton(label: 'Huỷ', variant: AppButtonVariant.secondary),
            const AppButton(
              label: 'Xóa',
              variant: AppButtonVariant.destructive,
            ),
            const AppButton(
              label: 'Liên kết',
              variant: AppButtonVariant.text,
              compact: true,
            ),
            AppButton(
              label: 'Quẹt thẻ',
              icon: Icons.qr_code_2,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
    expect(find.text('Đăng nhập'), findsOneWidget);
    expect(find.text('Huỷ'), findsOneWidget);
    expect(find.text('Xóa'), findsOneWidget);
    expect(find.text('Quẹt thẻ'), findsOneWidget);
  });

  testWidgets('AppButton onPressed disables interaction', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        AppButton(label: 'OK', onPressed: () => taps += 1),
      ),
    );
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(taps, 1);

    await tester.pumpWidget(wrap(const AppButton(label: 'OK')));
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets(
    'AppButton onPressedAsync shows loading and blocks duplicate taps',
    (tester) async {
      final completer = Completer<void>();
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Lưu',
            onPressedAsync: () {
              calls += 1;
              return completer.future;
            },
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Lưu'));
      await tester.pump();
      expect(calls, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Lưu'));
      await tester.pump();
      expect(calls, 1);

      completer.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  testWidgets('AppBadge renders label with dot', (tester) async {
    await tester.pumpWidget(
      wrap(
        const Column(
          children: <Widget>[
            AppBadge(label: 'ACTIVE'),
            AppBadge(label: 'Sắp thi', tone: AppBadgeTone.warning),
            AppBadgeCount(count: 99),
            AppBadgeCount(count: 120),
            AppBadgeDot(),
          ],
        ),
      ),
    );
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('Sắp thi'), findsOneWidget);
    expect(find.text('99'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
  });

  testWidgets('AppCard tap invokes onTap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(
        AppCard(
          onTap: () => taps += 1,
          child: const Text('GPA tích lũy'),
        ),
      ),
    );
    await tester.tap(find.text('GPA tích lũy'));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('AppTextField shows label and hint', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AppTextField(
          label: 'Email sinh viên',
          hintText: 'sv01@school.edu.vn',
          icon: Icons.mail,
        ),
      ),
    );
    expect(find.text('Email sinh viên'), findsOneWidget);
    expect(find.text('sv01@school.edu.vn'), findsOneWidget);
  });

  testWidgets('AppTextField password preset toggles obscure internally', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const AppTextField(
          type: AppTextFieldType.password,
          label: 'Mật khẩu',
          isRequired: true,
        ),
      ),
    );
    expect(find.text(' *'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('AppTextField clear button clears controller text', (
    tester,
  ) async {
    final ctrl = TextEditingController(text: 'SV20260001');
    addTearDown(ctrl.dispose);

    await tester.pumpWidget(
      wrap(AppTextField(controller: ctrl, showClearButton: true)),
    );
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump();
    expect(ctrl.text, isEmpty);
    expect(find.byIcon(Icons.close_rounded), findsNothing);
  });

  testWidgets('AppSegmentedTab switches selection', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      wrap(
        StatefulBuilder(
          builder: (context, setState) => AppSegmentedTab<String>(
            items: const <AppSegmentedTabItem<String>>[
              AppSegmentedTabItem<String>(label: 'Thời khóa biểu'),
              AppSegmentedTabItem<String>(label: 'Lịch thi (2)'),
            ],
            selectedIndex: index,
            onChanged: (next) {
              index = next;
              setState(() {});
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Lịch thi (2)'));
    await tester.pumpAndSettle();
    expect(index, 1);
  });

  testWidgets('AppScreenHeader shows title, subtitle and back', (tester) async {
    var backs = 0;
    await tester.pumpWidget(
      wrap(
        Align(
          alignment: Alignment.topCenter,
          child: AppScreenHeader(
            title: 'Bảng điểm & GPA',
            subtitle: 'Hệ quy chuẩn: Tùy chỉnh (4.0)',
            onBack: () => backs += 1,
          ),
        ),
      ),
    );
    expect(find.text('Bảng điểm & GPA'), findsOneWidget);
    expect(find.text('Hệ quy chuẩn: Tùy chỉnh (4.0)'), findsOneWidget);
    await tester.tap(find.byType(AppIconButton));
    await tester.pump();
    expect(backs, 1);
  });
}
