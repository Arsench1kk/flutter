String? titleError(String? value) =>
    (value?.trim().isEmpty ?? true) ? 'Enter a title' : null;

String? pagesError(String? value) {
  final pages = int.tryParse(value?.trim() ?? '');
  return pages == null || pages < 0
      ? 'Enter a non-negative whole number'
      : null;
}
