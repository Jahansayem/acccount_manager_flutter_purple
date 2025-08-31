import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:intl/intl.dart';

/// Form page for creating or editing a customer
class CustomerFormPage extends ConsumerStatefulWidget {
  /// Creates a customer form page
  const CustomerFormPage({
    super.key,
    required this.accountId,
    this.customer,
  });

  /// ID of the account this customer belongs to
  final String accountId;

  /// Optional customer to edit. If null, a new customer will be created.
  final CustomerEntity? customer;

  @override
  ConsumerState<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends ConsumerState<CustomerFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _customerNameController;
  late TextEditingController _customerEmailController;
  late TextEditingController _customerPhoneController;
  late TextEditingController _purchaseDateController;
  late TextEditingController _durationDaysController;
  late TextEditingController _amountPaidController;
  late TextEditingController _notesController;

  PaymentStatus _selectedPaymentStatus = PaymentStatus.due;
  RenewalStatus _selectedRenewalStatus = RenewalStatus.pending;
  int? _selectedSlotNumber;
  DateTime? _purchaseDate;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _customerNameController = TextEditingController(text: widget.customer?.customerName);
    _customerEmailController = TextEditingController(text: widget.customer?.customerEmail);
    _customerPhoneController = TextEditingController(text: widget.customer?.customerPhone);
    _purchaseDate = widget.customer?.purchaseDate;
    _durationDaysController = TextEditingController(text: widget.customer?.durationDays.toString());
    _amountPaidController = TextEditingController(text: widget.customer?.amountPaid.toStringAsFixed(2));
    _notesController = TextEditingController(text: widget.customer?.notes);

    if (widget.customer != null) {
      _selectedPaymentStatus = widget.customer!.paymentStatus;
      _selectedRenewalStatus = widget.customer!.renewalStatus;
      _selectedSlotNumber = widget.customer!.slotNumber;
    }

    _purchaseDateController = TextEditingController(
      text: _purchaseDate != null
          ? DateFormat("yyyy-MM-dd").format(_purchaseDate!)
          : "",
    );

    _calculateExpiryDate();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerPhoneController.dispose();
    _purchaseDateController.dispose();
    _durationDaysController.dispose();
    _amountPaidController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateExpiryDate() {
    if (_purchaseDate != null && _durationDaysController.text.isNotEmpty) {
      final duration = int.tryParse(_durationDaysController.text);
      if (duration != null) {
        setState(() {
          _expiryDate = _purchaseDate!.add(Duration(days: duration));
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _purchaseDate = picked;
        _purchaseDateController.text = DateFormat("yyyy-MM-dd").format(picked);
        _calculateExpiryDate();
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_purchaseDate == null || _expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select purchase date and duration')),
      );
      return;
    }

    final customerNotifier = ref.read(customerNotifierProvider(widget.accountId).notifier);

    try {
      if (widget.customer == null) {
        // Create new customer
        await customerNotifier.addCustomer(
          CustomerEntity(
            id: '', // Supabase will generate this
            accountId: widget.accountId,
            customerName: _customerNameController.text,
            customerEmail: _customerEmailController.text.isEmpty ? null : _customerEmailController.text,
            customerPhone: _customerPhoneController.text.isEmpty ? null : _customerPhoneController.text,
            purchaseDate: _purchaseDate!,
            durationDays: int.parse(_durationDaysController.text),
            expiryDate: _expiryDate!,
            amountPaid: double.parse(_amountPaidController.text),
            paymentStatus: _selectedPaymentStatus,
            notes: _notesController.text.isEmpty ? null : _notesController.text,
            slotNumber: _selectedSlotNumber!,
            renewalStatus: _selectedRenewalStatus,
          ),
        );
      } else {
        // Update existing customer
        final updatedCustomer = widget.customer!.copyWith(
          customerName: _customerNameController.text,
          customerEmail: _customerEmailController.text.isEmpty ? null : _customerEmailController.text,
          customerPhone: _customerPhoneController.text.isEmpty ? null : _customerPhoneController.text,
          purchaseDate: _purchaseDate!,
          durationDays: int.parse(_durationDaysController.text),
          expiryDate: _expiryDate!,
          amountPaid: double.parse(_amountPaidController.text),
          paymentStatus: _selectedPaymentStatus,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          slotNumber: _selectedSlotNumber!,
          renewalStatus: _selectedRenewalStatus,
        );
        await customerNotifier.updateCustomer(updatedCustomer);
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save customer: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final availableSlotsAsync = ref.watch(availableSlotsProvider(widget.accountId));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customer == null ? 'Add Customer' : 'Edit Customer'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _customerNameController,
                decoration: const InputDecoration(
                  labelText: 'Customer Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customerEmailController,
                decoration: const InputDecoration(
                  labelText: 'Customer Email (Optional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value != null && value.isNotEmpty && !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _customerPhoneController,
                decoration: const InputDecoration(
                  labelText: 'Customer Phone (Optional)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purchaseDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Purchase Date',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a purchase date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _durationDaysController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (Days)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _calculateExpiryDate(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter duration in days';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_expiryDate != null)
                TextFormField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Expiry Date',
                    border: const OutlineInputBorder(),
                    hintText: DateFormat("yyyy-MM-dd").format(_expiryDate!),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountPaidController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount Paid',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter amount paid';
                  }
                  if (double.tryParse(value) == null || double.parse(value) < 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PaymentStatus>(
                value: _selectedPaymentStatus,
                decoration: const InputDecoration(
                  labelText: 'Payment Status',
                  border: OutlineInputBorder(),
                ),
                items: PaymentStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (status) {
                  setState(() {
                    _selectedPaymentStatus = status!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<RenewalStatus>(
                value: _selectedRenewalStatus,
                decoration: const InputDecoration(
                  labelText: 'Renewal Status',
                  border: OutlineInputBorder(),
                ),
                items: RenewalStatus.values.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (status) {
                  setState(() {
                    _selectedRenewalStatus = status!;
                  });
                },
              ),
              const SizedBox(height: 16),
              availableSlotsAsync.when(
                data: (slots) {
                  final allSlots = (widget.customer != null && !slots.contains(widget.customer!.slotNumber))
                      ? [widget.customer!.slotNumber, ...slots]
                      : slots;
                  allSlots.sort();

                  return DropdownButtonFormField<int>(
                    value: _selectedSlotNumber,
                    decoration: const InputDecoration(
                      labelText: 'Slot Number',
                      border: OutlineInputBorder(),
                    ),
                    items: allSlots.map((slot) {
                      return DropdownMenuItem(
                        value: slot,
                        child: Text('Slot $slot'),
                      );
                    }).toList(),
                    onChanged: (slot) {
                      setState(() {
                        _selectedSlotNumber = slot!;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a slot number';
                      }
                      return null;
                    },
                  );
                },
                loading: () => const CircularProgressIndicator(),
                error: (error, stackTrace) => Text('Error loading slots: $error'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: availableSlotsAsync.isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: availableSlotsAsync.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.customer == null ? 'Add Customer' : 'Update Customer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

