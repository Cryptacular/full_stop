import 'package:widgetbook/widgetbook.dart';

/// The use cases of the component named [componentName] (e.g. `HomeScreen`),
/// wherever it sits in the generated navigation tree.
List<WidgetbookUseCase> useCasesOf(
  List<WidgetbookNode> nodes,
  String componentName,
) {
  for (final node in nodes) {
    if (node is WidgetbookComponent && node.name == componentName) {
      return node.useCases;
    }
    final found = useCasesOf(node.children ?? const [], componentName);
    if (found.isNotEmpty) return found;
  }
  return const [];
}
