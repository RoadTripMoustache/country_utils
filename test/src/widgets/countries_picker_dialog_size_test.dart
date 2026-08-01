import "package:country_utils/country_utils.dart";
import "package:country_utils/src/services/cache_service.dart";
import "package:country_utils/src/widgets/dialog_layout.dart";
import "package:country_utils/src/widgets/selection_multi_dialog.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "../../dummies/dummy_localized_strings.dart";
import "../../helpers.dart";

void main() {
  setUp(() => CacheService.updateLocalizedStrings(dummyLocalizedStrings));

  /// Forces the test surface to [size] and restores it after the test.
  void setSurfaceSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Pumps [buildPickerDialog] with a child sized to [childSize].
  ///
  /// The child reproduces how the selection dialogs size themselves (an
  /// explicitly sized box), so the rendered child size reflects what the
  /// layout produced by [buildPickerDialog] actually allows.
  Future<Key> pumpPickerDialog(
    WidgetTester tester, {
    required Size? dialogSize,
    required Size childSize,
  }) async {
    const childKey = Key("dialog-child");
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => buildPickerDialog(
            context: context,
            dialogSize: dialogSize,
            child: SizedBox(
              key: childKey,
              width: childSize.width,
              height: childSize.height,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return childKey;
  }

  group("dialog_layout", () {
    test("useSafeAreaForDialog is true only when no size is provided", () {
      expect(useSafeAreaForDialog(null), isTrue);
      expect(useSafeAreaForDialog(const Size(300, 400)), isFalse);
    });

    testWidgets("honors a dialogSize larger than the compact cap",
        (WidgetTester tester) async {
      setSurfaceSize(tester, const Size(1000, 1000));
      const requestedSize = Size(700, 600);

      final childKey = await pumpPickerDialog(
        tester,
        dialogSize: requestedSize,
        childSize: requestedSize,
      );

      expect(tester.getSize(find.byKey(childKey)), requestedSize);
    });

    testWidgets("renders full screen when dialogSize covers the screen",
        (WidgetTester tester) async {
      const screenSize = Size(400, 800);
      setSurfaceSize(tester, screenSize);

      final childKey = await pumpPickerDialog(
        tester,
        dialogSize: screenSize,
        childSize: screenSize,
      );

      expect(find.byType(Dialog), findsOneWidget);
      expect(tester.getSize(find.byKey(childKey)), screenSize);
    });

    testWidgets("caps the layout to the compact size when dialogSize is null",
        (WidgetTester tester) async {
      setSurfaceSize(tester, const Size(1000, 1000));

      // The child asks for far more than the cap; it must be constrained.
      final childKey = await pumpPickerDialog(
        tester,
        dialogSize: null,
        childSize: const Size(1000, 1000),
      );

      final Size size = tester.getSize(find.byKey(childKey));
      expect(size.width, lessThanOrEqualTo(kCompactDialogMaxWidth));
      expect(size.height, lessThanOrEqualTo(kCompactDialogMaxHeight));
    });
  });

  // Integration test kept last: opening the real picker dialog loads every
  // country flag asynchronously, so nothing should run after it.
  group("RTMCountriesPicker integration", () {
    testWidgets("passes dialogSize through to the selection dialog",
        (WidgetTester tester) async {
      setSurfaceSize(tester, const Size(1000, 1000));
      const requestedSize = Size(700, 600);

      await tester.pumpLocalizedWidget(
        const RTMCountriesPicker(dialogSize: requestedSize),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();

      expect(find.byType(RTMSelectionMultiDialog), findsOneWidget);
      expect(
        tester.getSize(find.byType(RTMSelectionMultiDialog)),
        requestedSize,
      );
    });
  });
}
