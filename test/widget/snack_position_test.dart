import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simkeeper/core/widgets/glass_ui.dart';

import '../helpers/app_harness.dart';

void main() {
  testWidgets('Material snackbars sit just above the floating tab bar', (
    tester,
  ) async {
    await pumpApp(tester);
    showSnack(tester.element(find.text('Welcome to SIMKeeper')), 'Saved');
    await settle(tester, 20);
    final snack = tester.getRect(find.byType(SnackBar));
    final bar = tester.getRect(find.byTooltip('Connections'));
    // Above the bar (bar's tap target is inside the floating bar) and not
    // floating far above it.
    expect(snack.bottom, lessThanOrEqualTo(bar.top));
    expect(bar.top - snack.bottom, lessThan(60));
  });
}
