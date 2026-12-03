import 'package:selector_plus/selector_plus.dart';
import 'package:material_ui/material_ui.dart';

class DropdownSuffixProps {
  final ClearButtonProps clearButtonProps;
  final DropdownButtonProps dropdownButtonProps;
  final TextDirection? direction;

  const DropdownSuffixProps({
    this.clearButtonProps = const ClearButtonProps(),
    this.dropdownButtonProps = const DropdownButtonProps(),
    this.direction = TextDirection.ltr,
  });
}
