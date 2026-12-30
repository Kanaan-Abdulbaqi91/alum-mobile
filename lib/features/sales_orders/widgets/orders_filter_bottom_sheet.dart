import 'package:flutter/material.dart';

class OrdersFilterBottomSheet extends StatefulWidget {
  final String currentCustomerId;
  final String currentPreparerId;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final Function(String customerId, String preparerId, DateTime? dateFrom, DateTime? dateTo) onApply;

  const OrdersFilterBottomSheet({
    super.key,
    required this.currentCustomerId,
    required this.currentPreparerId,
    this.dateFrom,
    this.dateTo,
    required this.onApply,
  });

  @override
  State<OrdersFilterBottomSheet> createState() => _OrdersFilterBottomSheetState();
}

class _OrdersFilterBottomSheetState extends State<OrdersFilterBottomSheet> {
  late String _selectedCustomerId;
  late String _selectedPreparerId;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void initState() {
    super.initState();
    _selectedCustomerId = widget.currentCustomerId;
    _selectedPreparerId = widget.currentPreparerId;
    _dateFrom = widget.dateFrom;
    _dateTo = widget.dateTo;
  }

  @override
  Widget build(BuildContext context) {
    
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Customer Filter Placeholder
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Customer', border: OutlineInputBorder()),
            initialValue: _selectedCustomerId,
            items: const [
              DropdownMenuItem(value: 'all', child: Text('All Customers')),
              DropdownMenuItem(value: '1', child: Text('Customer 1')),
              DropdownMenuItem(value: '2', child: Text('Customer 2')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedCustomerId = val);
            },
          ),
          const SizedBox(height: 16),
          // Preparer Filter Placeholder
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Preparer', border: OutlineInputBorder()),
            initialValue: _selectedPreparerId,
            items: const [
              DropdownMenuItem(value: 'all', child: Text('All Preparers')),
              DropdownMenuItem(value: '1', child: Text('Preparer 1')),
              DropdownMenuItem(value: '2', child: Text('Preparer 2')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedPreparerId = val);
            },
          ),
          const SizedBox(height: 16),
          // Date Range Placeholders
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _dateFrom ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) setState(() => _dateFrom = date);
                  },
                  child: Text(_dateFrom != null ? '${_dateFrom!.day}/${_dateFrom!.month}/${_dateFrom!.year}' : 'Date From'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _dateTo ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (date != null) setState(() => _dateTo = date);
                  },
                  child: Text(_dateTo != null ? '${_dateTo!.day}/${_dateTo!.month}/${_dateTo!.year}' : 'Date To'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedCustomerId = 'all';
                      _selectedPreparerId = 'all';
                      _dateFrom = null;
                      _dateTo = null;
                    });
                  },
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () {
                    widget.onApply(_selectedCustomerId, _selectedPreparerId, _dateFrom, _dateTo);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
