import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rice_weight_manager/main.dart';
import 'package:rice_weight_manager/main_ios_preview.dart';
import 'package:rice_weight_manager/services/app_settings_service.dart';

void main() {
  testWidgets('RiceWeightManagerApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const RiceWeightManagerApp());
    expect(find.byType(Image), findsWidgets);
    expect(find.text(AppSettingsService.instance.tr('app_title')), findsOneWidget);
  });

  testWidgets('IosScreenPreviewShell renders iPhone frame with TargetPlatform.iOS',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const IosScreenPreviewShell());
    await tester.pump();

    expect(find.text('iOS Manual Testing Preview'), findsOneWidget);
    expect(find.text('iPhone 16 Pro (393×852)'), findsOneWidget);
    expect(find.byType(RiceWeightManagerApp), findsOneWidget);
  });
}
