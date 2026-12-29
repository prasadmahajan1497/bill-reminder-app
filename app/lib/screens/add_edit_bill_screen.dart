import 'package:flutter/material.dart';

import '../controllers/bill_store.dart';
import '../models/bill.dart';
import '../utils/date_math.dart';
import '../utils/formatters.dart';

class AddEditBillScreen extends StatefulWidget {
  const AddEditBillScreen({
    super.key,
    required this.store,
    this.existingBill,
  });

  final BillStore store;
  final Bill? existingBill;

  @override
  State<AddEditBillScreen> createState() => _AddEditBillScreenState();
}

class _AddEditBillScreenState extends State<AddEditBillScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  DateTime? _dueDate;
  String _category = 'Electricity';
  BillRepeat _repeat = BillRepeat.monthly;
  BillRemindOption _remind = BillRemindOption.oneDayBefore;
  String? _dateError;
  bool _saving = false;

  bool get _isEditing => widget.existingBill != null;

  @override
  void initState() {
    super.initState();
    final bill = widget.existingBill;
    _nameController = TextEditingController(text: bill?.name ?? '');
    _amountController = TextEditingController(
      text: bill == null
          ? ''
          : (bill.amount == bill.amount.roundToDouble()
              ? bill.amount.toStringAsFixed(0)
              : bill.amount.toStringAsFixed(2)),
    );
    _noteController = TextEditingController(text: bill?.note ?? '');
    _dueDate = bill?.dueDate ?? DateMath.dateOnly(DateTime.now()).add(const Duration(days: 7));
    _category = bill?.category ?? 'Electricity';
    _repeat = bill?.repeat ?? BillRepeat.monthly;
    _remind = bill?.remindOption ?? BillRemindOption.oneDayBefore;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) {
      setState(() {
        _dueDate = DateMath.dateOnly(picked);
        _dateError = null;
      });
    }
  }

  Future<void> _save() async {
    final validForm = _formKey.currentState?.validate() ?? false;
    final trimmedName = _nameController.text.trim();
    final parsedAmount = double.tryParse(_amountController.text.trim());
    if (_dueDate == null) {
      setState(() => _dateError = 'Please choose a due date.');
    }
    if (!validForm ||
        trimmedName.isEmpty ||
        parsedAmount == null ||
        parsedAmount <= 0 ||
        _dueDate == null) {
      return;
    }

    setState(() => _saving = true);
    final amount = parsedAmount;
    final due = DateMath.dateOnly(_dueDate!);

    if (_isEditing) {
      final updated = widget.existingBill!.copyWith(
        name: trimmedName,
        amount: amount,
        dueDate: due,
        category: _category,
        repeat: _repeat,
        remindOption: _remind,
        note: _noteController.text.trim(),
      );
      await widget.store.updateBill(updated);
    } else {
      final newBill = Bill(
        id: 'bill-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmedName,
        amount: amount,
        dueDate: due,
        anchorDay: due.day,
        category: _category,
        repeat: _repeat,
        remindOption: _remind,
        note: _noteController.text.trim(),
      );
      await widget.store.addBill(newBill);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Bill updated.' : 'Bill saved & reminder set!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remindTime =
        AppFormatters.timeOfDay(widget.store.settings.defaultReminderTime);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Bill' : 'Add Bill'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text('Bill Name *', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Electricity Bill, House Rent',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a bill name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text('Amount (₹) *', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                prefixText: '₹ ',
                hintText: 'e.g. 1500',
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return 'Please enter the bill amount.';
                final parsed = double.tryParse(text);
                if (parsed == null || parsed <= 0) {
                  return 'Amount must be greater than 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            Text('Due Date *', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pickDueDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: _dateError,
                  suffixIcon: const Icon(Icons.calendar_today_rounded),
                ),
                child: Text(
                  _dueDate == null
                      ? 'Choose due date'
                      : AppFormatters.shortDate(_dueDate!),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (_dueDate?.day == 31 && _repeat == BillRepeat.monthly) ...[
              const SizedBox(height: 6),
              Text(
                'Shorter months (like Feb & Apr) will automatically use their last day.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text('Category', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BillCategory.defaults.map((cat) {
                final selected = _category == cat.name;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat.name),
                  avatar: Icon(cat.icon, size: 18),
                  label: Text(cat.name),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Repeat', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            SegmentedButton<BillRepeat>(
              segments: BillRepeat.values
                  .map(
                    (r) => ButtonSegment<BillRepeat>(
                      value: r,
                      label: Text(r.label),
                    ),
                  )
                  .toList(),
              selected: {_repeat},
              onSelectionChanged: (set) => setState(() => _repeat = set.first),
            ),
            const SizedBox(height: 20),
            Text(
              'Remind Me (at $remindTime)',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BillRemindOption.values.map((opt) {
                final selected = _remind == opt;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => setState(() => _remind = opt),
                  label: Text(opt.label),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Note (optional)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Account number, UPI handle, or reminder note',
              ),
            ),
            const SizedBox(height: 26),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'Save Changes' : 'Save Bill'),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
