# SelectorPlus

[![pub.dev version](https://img.shields.io/pub/v/selector_plus.svg)](https://pub.dev/packages/selector_plus)
[![MIT license](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

SelectorPlus is a Flutter field for selecting one or more items from a searchable list. It supports local and remote sources, persistent pins, usage-based shortcuts, and inline suggestions. The package builds on [dropdown_search by Salim Lachdhaf](https://github.com/salim-lachdhaf/dropdown_search).

## Installation

The dependencies require Dart 3.13 or later in the 3.x series and Flutter 3.47 or later.

```yaml
dependencies:
  material_ui: ^1.12.0
  selector_plus: ^1.0.0
```

The widget examples below use these imports.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:selector_plus/selector_plus.dart';
```

## Single and multiple selections

A synchronous source can return the full list. With the search box enabled, SelectorPlus filters that list locally using the displayed text or a custom `filterFn`.

```dart
Widget categorySelector(ValueChanged<String?> onChanged) {
  return SelectorPlus<String>(
    items: (filter, page) => ['Books', 'Games', 'Music'],
    selectedItem: 'Books',
    onChanged: onChanged,
    decoratorProps: const DropDownDecoratorProps(
      decoration: InputDecoration(labelText: 'Category'),
    ),
    suffixProps: const DropdownSuffixProps(
      clearButtonProps: ClearButtonProps(isVisible: true),
    ),
    popupProps: const PopupProps.menu(showSearchBox: true),
  );
}
```

Use `itemAsString` for an object's display label and `compareFn` to match the same logical item across loads.

```dart
class City {
  const City(this.id, this.name);

  final int id;
  final String name;
}

Widget citySelector(List<City> cities, ValueChanged<City?> onChanged) {
  return SelectorPlus<City>(
    items: (filter, page) => cities,
    itemAsString: (city) => city.name,
    compareFn: (a, b) => a.id == b.id,
    onChanged: onChanged,
  );
}
```

`Mode.form` is the default. Inside a Flutter `Form`, use `validator` with `FormState.validate()` and `onSaved` with `FormState.save()`. Single-selection callbacks receive a nullable value. Multi-selection callbacks receive a list, with an empty list representing a cleared field.

```dart
Widget toppingsSelector(ValueChanged<List<String>> onSaved) {
  return SelectorPlus<String>.multiSelection(
    items: (filter, page) => ['Olives', 'Onions', 'Peppers', 'Mushrooms'],
    selectedItems: const ['Olives'],
    popupProps: const PopupPropsMultiSelection.dialog(showSearchBox: true),
    autoValidateMode: AutovalidateMode.onUserInteraction,
    validator: (items) =>
        items == null || items.isEmpty ? 'Choose at least one topping' : null,
    onBeforeChange: (previous, next) async => next.length <= 3,
    onSaved: (items) => onSaved(items ?? const []),
  );
}
```

## Popup and field modes

| Presentation | Single selection | Multiple selections |
| --- | --- | --- |
| Anchored menu | `PopupProps.menu()` | `PopupPropsMultiSelection.menu()` |
| Dialog | `PopupProps.dialog()` | `PopupPropsMultiSelection.dialog()` |
| Modal bottom sheet | `PopupProps.modalBottomSheet()` | `PopupPropsMultiSelection.modalBottomSheet()` |
| Scaffold bottom sheet | `PopupProps.bottomSheet()` | `PopupPropsMultiSelection.bottomSheet()` |

Use `Mode.custom` with `dropdownBuilder` to supply the field's appearance. SelectorPlus handles taps on the builder's content. In multi-selection mode the builder receives a list of selected items.

```dart
Widget customSelector() {
  return SelectorPlus<String>(
    mode: Mode.custom,
    items: (filter, page) => ['Light', 'Dark', 'System'],
    dropdownBuilder: (context, selected) => Chip(
      avatar: const Icon(Icons.palette_outlined),
      label: Text(selected ?? 'Choose appearance'),
    ),
    popupProps: const PopupProps.modalBottomSheet(),
  );
}
```

Use `onBeforePopupOpening` and `onBeforeChange` to check whether to proceed. Returning `false` cancels the action. In form mode, use `DropDownDecoratorProps` for decorations and `DropdownSuffixProps` for field buttons. Use `itemBuilder` for rows, `emptyBuilder`, `loadingBuilder` and `errorBuilder` for list states, and `containerBuilder` to wrap the popup.

## Async search and pagination

`items` receives the search term and optional `LoadProps`. Delegate filtering to the server with `disableFilter: true`. With infinite scroll enabled, return up to `take` results starting at offset `skip`. A short page signals the end.

```dart
Widget remoteSelector(
  Future<List<String>> Function(String query, int offset, int limit) fetch,
) {
  return SelectorPlus<String>(
    items: (filter, page) {
      final request = page ?? const LoadProps(take: 20);
      return fetch(filter, request.skip, request.take);
    },
    popupProps: const PopupProps.dialog(
      showSearchBox: true,
      searchDelay: Duration(milliseconds: 300),
      disableFilter: true,
      infiniteScrollProps: InfiniteScrollProps(loadProps: LoadProps(take: 20)),
      emptyBuilder: noResults,
      loadingBuilder: loadingResults,
      errorBuilder: failedResults,
    ),
  );
}

Widget noResults(BuildContext context, String query) =>
    const Center(child: Text('No results'));
Widget loadingResults(BuildContext context, String query) =>
    const Center(child: CircularProgressIndicator());
Widget failedResults(BuildContext context, String query, Object? error) =>
    const Center(child: Text('Could not load results'));
```

Use the same callback without `infiniteScrollProps` for an async source that returns all matching items.

## Item loading and single-result selection

| Mode | When items load |
| --- | --- |
| `ItemsLoadMode.onOpen` | Each time the popup opens. Supports remote search and pagination. |
| `ItemsLoadMode.onFirstOpen` | On the first successful load. Later openings reuse the in-memory list and filter locally. |
| `ItemsLoadMode.manual` | When you call `loadItems()`. Popup openings reuse that list and filter locally. |

Cached modes expect the full collection and require infinite scrolling to be disabled. Keep the key in your widget's state so it survives rebuilds.

```dart
final selectorKey = GlobalKey<SelectorPlusState<String>>();

Widget manualSelector() {
  return Column(
    children: [
      OutlinedButton(
        onPressed: () async {
          await selectorKey.currentState?.loadItems();
        },
        child: const Text('Load or refresh'),
      ),
      SelectorPlus<String>(
        key: selectorKey,
        itemsLoadMode: ItemsLoadMode.manual,
        items: (filter, page) async => ['Basic', 'Standard', 'Premium'],
        popupProps: const PopupProps.menu(showSearchBox: true),
      ),
    ],
  );
}
```

In single-selection mode, set `PopupProps.itemClickProps` to `const ClickProps(autoSelectIfOnlyOne: true)` to select a sole eligible result on open. Set both `autoSelectIfOnlyOne` and `autoSelectIfOnlyOneOnSearch` to enable the same behavior while searching.

## Smart selection

`SmartSelectionProps` ranks single-selection choices by taps within a rolling `usageRange`. A stable tag scopes history and stable serializers identify items across sessions. The popup builder receives up to three verified choices. Set `autoSelect: true` to apply a unique verified winner after the original items load when the field has no explicit selection. To verify choices before the first popup opens, call `loadItems()` after the field mounts.

```dart
Widget smartSelector() {
  return SelectorPlus<String>(
    items: (filter, page) => ['London', 'Paris', 'Tokyo'],
    itemsLoadMode: ItemsLoadMode.onFirstOpen,
    popupProps: const PopupProps.dialog(showSearchBox: true),
    smartSelectionProps: SmartSelectionProps<String>(
      tag: 'destination-history',
      usageRange: const Duration(days: 7),
      autoSelect: true,
      itemToString: (item) => item,
      itemFromString: (stored) => stored,
      listBuilder: (context, items, selectItem) => Wrap(
        spacing: 8,
        children: [
          for (final item in items)
            ActionChip(label: Text(item), onPressed: () => selectItem(item)),
        ],
      ),
    ),
  );
}
```

## Persistent pins and inline suggestions

Pinned rows appear first, in oldest-pin-first order, and follow the popup's search filter. Use the five-argument `itemBuilder` to render a pin button. Suggestions come from a separate list and appear below the field on its first frame, before the popup opens.

```dart
final destinationKey = GlobalKey<SelectorPlusState<String>>();

Widget destinationSelector() {
  return SelectorPlus<String>(
    key: destinationKey,
    items: (filter, page) => ['London', 'Paris', 'Tokyo'],
    popupProps: PopupProps<String>.dialog(
      showSearchBox: true,
      showSelectedItems: true,
      pinnedItemsProps: PinnedItemsProps<String>(
        showPinnedItems: true,
        pinnedItemsTag: 'destinations',
        pinnedItemsEntityTransformer: (stored) => stored,
        pinnedItemsStringTransformer: (item) => item,
      ),
      suggestedItemProps: const SuggestedItemProps<String>(
        showSuggestedItems: true,
        suggestedItems: ['Paris'],
      ),
      itemBuilder: (context, item, isDisabled, isSelected, isPinned) {
        return ListTile(
          title: Text(item),
          enabled: !isDisabled,
          selected: isSelected,
          trailing: IconButton(
            tooltip: isPinned ? 'Unpin $item' : 'Pin $item',
            icon: Icon(isPinned ? Icons.push_pin : Icons.push_pin_outlined),
            onPressed: isDisabled
                ? null
                : () {
                    final state = destinationKey.currentState;
                    if (isPinned) {
                      state?.popupRemovePinnedItem(item);
                    } else {
                      state?.popupAddPinnedItem(item);
                    }
                  },
          ),
        );
      },
    ),
  );
}
```

Use `SuggestedItemProps.suggestedItemBuilder` to customize shortcut content. Its arguments are `(context, item, isSelected)`.

## Clearing persisted history

```dart
Future<void> clearSavedChoices() async {
  await SelectorPlusCache.clearPinnedItems(tag: 'destinations');
  await SelectorPlusCache.clearSmartSelection(
    tag: 'destination-history',
    olderThan: const Duration(days: 30),
  );
}
```

Omit `tag` to clear across tags. `clearAll()` clears both kinds of history. With `olderThan`, `clearAll()` prunes only smart-selection usage strictly older than the cutoff, because pins have no expiration date. Reopen the popup to reload cleared pins. Use `loadItems()` to refresh the field's in-memory item list.

## Programmatic control

Access these members through `GlobalKey<SelectorPlusState<T>>.currentState` after the widget mounts.

| Action | API |
| --- | --- |
| Open and close the popup | `openSelectorPlus()`, `maybeOpenSelectorPlus()` (when a value is selected), `closeSelectorPlus()` |
| Read or update the field | `getSelectedItem`, `getSelectedItems`, `changeSelectedItem(item)`, `changeSelectedItems(items)`, `removeItem(item)`, `clear()` |
| Load or refresh the internal item list | `await loadItems()` |
| Query the provider directly | `await retrieveItems(filter: 'text', filterDisabledItems: true)` |
| Read the open popup | `getPopupState`, `popupGetItems`, `popupGetSelectedItems`, `popupIsAllItemSelected` |
| Edit and confirm popup selections | `popupSelectItems(items)`, `popupDeselectItems(items)`, `popupSelectAllItems()`, `popupDeselectAllItems()`, `popupOnValidate()`, `popupValidate(items)` |
| Manage pins in the open popup | `popupAddPinnedItem(item)`, `popupRemovePinnedItem(item)` |

`retrieveItems()` returns `null` when the source yields no results. Set `autoSelectIfOneItem: true` to apply a single result.

## License and acknowledgments

Released under the [MIT license](LICENSE). SelectorPlus includes work from dropdown_search by Salim Lachdhaf (`salim-lachdhaf`). See the [example app](example/) for runnable examples.
