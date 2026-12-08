import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_message.dart';
import '../../core/ui/progress_mark.dart';
import 'shelf_entry.dart';
import 'shelf_form_rules.dart';
import 'shelf_state.dart';

class ShelfFormScreen extends StatefulWidget {
  const ShelfFormScreen({required this.initial, super.key});

  final ShelfEntry initial;

  @override
  State<ShelfFormScreen> createState() => _ShelfFormScreenState();
}

class _ShelfFormScreenState extends State<ShelfFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial.title);
  late final _pages = TextEditingController(
    text: '${widget.initial.pagesRead}',
  );
  late final _review = TextEditingController(text: widget.initial.review);
  late final _dateText = TextEditingController();
  late String _status = widget.initial.status;
  late DateTime _date = widget.initial.targetDate;
  bool _saving = false;
  bool _asking = false;
  ApiException? _error;

  bool get _dirty =>
      _title.text != widget.initial.title ||
      _pages.text != '${widget.initial.pagesRead}' ||
      _review.text != widget.initial.review ||
      _status != widget.initial.status ||
      _date != widget.initial.targetDate;

  bool get _editing => widget.initial.id.isNotEmpty;

  @override
  void dispose() {
    _title.dispose();
    _pages.dispose();
    _review.dispose();
    _dateText.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dateText.text = MaterialLocalizations.of(context).formatMediumDate(_date);
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
    );
    if (value == null || !mounted) return;
    setState(() {
      _date = value;
      _dateText.text = MaterialLocalizations.of(context)
          .formatMediumDate(value);
    });
  }

  Future<void> _askToLeave(bool popped, ShelfEntry? result) async {
    if (popped || _saving || _asking) return;
    _asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Changes to this entry have not been saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _asking = false;
    if (mounted && discard == true) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (_saving || _form.currentState?.validate() != true) return;
    FocusScope.of(context).unfocus();
    final state = context.read<ShelfState>();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await state.save(
        widget.initial.copyWith(
          title: _title.text.trim(),
          pagesRead: int.parse(_pages.text.trim()),
          status: _status,
          targetDate: _date,
          review: _review.text.trim(),
        ),
      );
      if (mounted && saved != null) Navigator.pop(context, saved);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<ShelfEntry>(
    canPop: !_dirty && !_saving,
    onPopInvokedWithResult: _askToLeave,
    child: Scaffold(
      appBar: AppBar(
        title: Text(_editing ? 'Edit shelf entry' : 'Add to shelf'),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(20),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              ..._fields(),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    apiMessage(error),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const ProgressMark()
                    : const Text('Save entry'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  List<Widget> _fields() => [
    TextFormField(
      controller: _title,
      enabled: !_saving,
      decoration: const InputDecoration(labelText: 'Title'),
      validator: titleError,
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(
      initialValue: _status,
      decoration: const InputDecoration(labelText: 'Reading status'),
      onChanged: _saving
          ? null
          : (value) {
              if (value != null) setState(() => _status = value);
            },
      items: [
        for (final status in ShelfEntry.statuses)
          DropdownMenuItem(value: status, child: Text(status)),
      ],
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _pages,
      enabled: !_saving,
      decoration: const InputDecoration(labelText: 'Pages read'),
      validator: pagesError,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _dateText,
      enabled: !_saving,
      decoration: const InputDecoration(
        labelText: 'Target date',
        suffixIcon: Icon(Icons.event_outlined),
      ),
      readOnly: true,
      onTap: _pickDate,
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _review,
      enabled: !_saving,
      maxLines: 3,
      decoration: const InputDecoration(labelText: 'Reading notes'),
      textInputAction: TextInputAction.done,
      onTapOutside: _unfocus,
    ),
    const SizedBox(height: 20),
  ];

  void _unfocus(PointerDownEvent _) => FocusScope.of(context).unfocus();
}
