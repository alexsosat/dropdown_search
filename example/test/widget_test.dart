import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selector_plus/selector_plus.dart';

void main() {
  testWidgets('SelectorPlus reports a choice from its popup', (tester) async {
    final key = GlobalKey<SelectorPlusState<String>>();
    String? selected;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SelectorPlus<String>(
          key: key,
          items: (filter, page) => ['Paris', 'Tokyo'],
          popupProps: const PopupProps.dialog(),
          onChanged: (value) => selected = value,
        ),
      ),
    ));

    key.currentState!.openSelectorPlus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tokyo'));
    await tester.pumpAndSettle();

    expect(selected, 'Tokyo');
    expect(key.currentState!.getSelectedItem, 'Tokyo');
  });
}
