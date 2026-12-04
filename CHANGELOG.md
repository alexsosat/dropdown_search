## 1.0.1

* Display an error icon above the message in the default popup error view.
* Add widget tests for single selection and for confirming or dismissing pending changes in multi-selection dialogs.

## 1.0.0

Initial release of `selector_plus`, inspired by `dropdown_search` by Salim Lachdhaf (`salim-lachdhaf`).

### Features
* Single and multi-selection widgets (`SelectorPlus<T>` and `SelectorPlus<T>.multiSelection`).
* Four popup presentation modes: `menu`, `dialog`, `modalBottomSheet`, and `bottomSheet`.
* Two field modes: `Mode.form` (full `FormField` integration and validation) and `Mode.custom` (custom trigger widget).
* Synchronous, asynchronous, filtered, and paginated (`InfiniteScrollProps` / `LoadProps`) item loading.
* Configurable `ItemsLoadMode` (`onOpen`, `onFirstOpen`, and `manual`) with programmatic `loadItems()` and `retrieveItems()`.
* Usage-based `SmartSelectionProps` tracking recent user taps over a rolling `usageRange`, verified popup shortcut builders, and optional `autoSelect`.
* Persistent `PinnedItemsProps` keeping pinned rows at the top of the list across sessions, with `isPinned` support in `itemBuilder`.
* First-frame inline `SuggestedItemProps` rendered directly below the field without opening the popup.
* Single-result auto-selection options via `ClickProps` (`autoSelectIfOnlyOne` and `autoSelectIfOnlyOneOnSearch`).
* `SelectorPlusCache` API to clear smart-selection history and pinned items globally, by `tag`, or older than a retention `Duration`.
