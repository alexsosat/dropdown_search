import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:selector_plus/selector_plus.dart';

const _options = ['Apple', 'Banana', 'Cherry'];
final _selector = find.byType(SelectorPlus<String>);
final _confirm = find.widgetWithText(ElevatedButton, 'OK');

Finder _option(String label) => find.widgetWithText(ListTile, label);

Finder _multiOption(String label) =>
    find.ancestor(of: _option(label), matching: find.byType(InkResponse)).first;

Finder _fieldValue(String label) =>
    find.descendant(of: _selector, matching: find.text(label));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _mount(WidgetTester tester, SelectorPlus<String> selector) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: selector)));
  await tester.pumpAndSettle();
}

Future<void> _mountMulti(
    WidgetTester tester, List<List<String>> changes) async {
  await _mount(
    tester,
    SelectorPlus<String>.multiSelection(
      items: (filter, loadProps) => _options,
      selectedItems: const ['Apple'],
      popupProps: const PopupPropsMultiSelection.dialog(),
      onChanged: (items) => changes.add(List.of(items)),
    ),
  );
}

void _expectChecked(WidgetTester tester, List<bool> values) {
  expect(
    tester.widgetList<Checkbox>(find.byType(Checkbox)).map((box) => box.value),
    values,
  );
}

void main() {
  testWidgets('single selection replaces the field value and closes the dialog',
      (tester) async {
    final changes = <String?>[];
    await _mount(
      tester,
      SelectorPlus<String>(
        items: (filter, loadProps) => _options,
        selectedItem: 'Apple',
        popupProps: const PopupProps.dialog(),
        onChanged: changes.add,
      ),
    );

    expect(_fieldValue('Apple'), findsOneWidget);
    await _tap(tester, _selector);
    await _tap(tester, _option('Banana'));

    expect(_option('Banana'), findsNothing);
    expect(_fieldValue('Apple'), findsNothing);
    expect(_fieldValue('Banana'), findsOneWidget);
    expect(changes, ['Banana']);
  });

  testWidgets('multi-selection commits pending checkbox changes on OK',
      (tester) async {
    final changes = <List<String>>[];
    await _mountMulti(tester, changes);

    expect(_fieldValue('Apple'), findsOneWidget);
    await _tap(tester, _selector);
    _expectChecked(tester, [true, false, false]);
    await _tap(tester, _multiOption('Banana'));
    await _tap(tester, _multiOption('Cherry'));
    await _tap(tester, _multiOption('Apple'));

    _expectChecked(tester, [false, true, true]);
    expect(_fieldValue('Apple'), findsOneWidget);
    expect(changes, isEmpty);
    await _tap(tester, _confirm);

    expect(_confirm, findsNothing);
    expect(_fieldValue('Apple'), findsNothing);
    expect(_fieldValue('Banana'), findsOneWidget);
    expect(_fieldValue('Cherry'), findsOneWidget);
    expect(changes, [
      ['Banana', 'Cherry'],
    ]);
  });

  testWidgets('dismissing multi-selection discards pending checkbox changes',
      (tester) async {
    final changes = <List<String>>[];
    await _mountMulti(tester, changes);

    await _tap(tester, _selector);
    await _tap(tester, _multiOption('Banana'));
    _expectChecked(tester, [true, true, false]);
    // Tap outside the centered dialog to dismiss it through its modal barrier.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(_confirm, findsNothing);
    expect(_fieldValue('Apple'), findsOneWidget);
    expect(_fieldValue('Banana'), findsNothing);
    expect(changes, isEmpty);

    await _tap(tester, _selector);
    _expectChecked(tester, [true, false, false]);
  });
}
