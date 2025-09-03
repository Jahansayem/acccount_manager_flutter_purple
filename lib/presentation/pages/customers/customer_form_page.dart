import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/customer_entity.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/core/services/duration_service.dart';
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
  int? _autoAssignedSlotNumber;
  DateTime? _purchaseDate;
  DateTime? _expiryDate;
  List<int> _availableDurations = [];
  int? _selectedDuration;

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
      _autoAssignedSlotNumber = widget.customer!.slotNumber;
      _selectedDuration = widget.customer!.durationDays;
    }

    _purchaseDateController = TextEditingController(
      text: _purchaseDate != null
          ? DateFormat("yyyy-MM-dd").format(_purchaseDate!)
          : "",
    );

    _calculateExpiryDate();
    _loadDurations();
  }
  
  Future<void> _loadDurations() async {
    try {
      final durations = await DurationService.getDurations();
      setState(() {
        _availableDurations = durations;
        // Auto-assign first available slot when creating new customer
        if (widget.customer == null) {
          _autoAssignSlot();
        }
      });
    } catch (e) {
      print('Error loading durations: $e');
    }
  }
  
  Future<void> _autoAssignSlot() async {
    final availableSlotsAsync = ref.read(availableSlotsProvider(widget.accountId));
    availableSlotsAsync.when(
      data: (slots) {
        if (slots.isNotEmpty && _autoAssignedSlotNumber == null) {
          setState(() {
            _autoAssignedSlotNumber = slots.first; // Auto-assign first available slot
          });
        }
      },
      loading: () {},
      error: (error, stack) {},
    );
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
    if (_purchaseDate != null && _selectedDuration != null) {
      setState(() {
        _expiryDate = _purchaseDate!.add(Duration(days: _selectedDuration!));
        _durationDaysController.text = _selectedDuration.toString();
      });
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
    print('👤 CUSTOMER_FORM: _submitForm called');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ CUSTOMER_FORM: Form validation failed');
      return;
    }
    print('✅ CUSTOMER_FORM: Form validation passed');

    if (_purchaseDate == null || _expiryDate == null) {
      print('❌ CUSTOMER_FORM: Purchase date or expiry date is null');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select purchase date and duration')),
      );
      return;
    }

    if (_autoAssignedSlotNumber == null) {
      print('❌ CUSTOMER_FORM: No slot available for assignment');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No available slots for this account')),
      );
      return;
    }

    print('👤 CUSTOMER_FORM: Form data:');
    print('   Account ID: ${widget.accountId}');
    print('   Customer Name: ${_customerNameController.text}');
    print('   Customer Email: ${_customerEmailController.text.isEmpty ? 'null' : _customerEmailController.text}');
    print('   Customer Phone: ${_customerPhoneController.text.isEmpty ? 'null' : _customerPhoneController.text}');
    print('   Purchase Date: $_purchaseDate');
    print('   Duration Days: ${_durationDaysController.text}');
    print('   Expiry Date: $_expiryDate');
    print('   Amount Paid: ${_amountPaidController.text}');
    print('   Payment Status: $_selectedPaymentStatus');
    print('   Slot Number: $_autoAssignedSlotNumber (auto-assigned)');
    print('   Renewal Status: $_selectedRenewalStatus');

    final customerNotifier = ref.read(customerNotifierProvider(widget.accountId).notifier);
    print('👤 CUSTOMER_FORM: Customer notifier retrieved');

    try {
      if (widget.customer == null) {
        print('👤 CUSTOMER_FORM: Creating NEW customer...');
        
        final newCustomer = CustomerEntity(
          id: '', // Supabase will generate this
          accountId: widget.accountId,
          customerName: _customerNameController.text,
          customerEmail: _customerEmailController.text.isEmpty ? null : _customerEmailController.text,
          customerPhone: _customerPhoneController.text.isEmpty ? null : _customerPhoneController.text,
          purchaseDate: _purchaseDate!,
          durationDays: _selectedDuration!,
          expiryDate: _expiryDate!,
          amountPaid: double.parse(_amountPaidController.text),
          paymentStatus: _selectedPaymentStatus,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          slotNumber: _autoAssignedSlotNumber!,
          renewalStatus: _selectedRenewalStatus,
        );
        
        print('👤 CUSTOMER_FORM: CustomerEntity created, calling addCustomer...');
        await customerNotifier.addCustomer(newCustomer);
        print('✅ CUSTOMER_FORM: addCustomer call completed successfully');
      } else {
        print('👤 CUSTOMER_FORM: Updating EXISTING customer...');
        final updatedCustomer = widget.customer!.copyWith(
          customerName: _customerNameController.text,
          customerEmail: _customerEmailController.text.isEmpty ? null : _customerEmailController.text,
          customerPhone: _customerPhoneController.text.isEmpty ? null : _customerPhoneController.text,
          purchaseDate: _purchaseDate!,
          durationDays: _selectedDuration!,
          expiryDate: _expiryDate!,
          amountPaid: double.parse(_amountPaidController.text),
          paymentStatus: _selectedPaymentStatus,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
          slotNumber: _autoAssignedSlotNumber!,
          renewalStatus: _selectedRenewalStatus,
        );
        await customerNotifier.updateCustomer(updatedCustomer);
        print('✅ CUSTOMER_FORM: updateCustomer call completed successfully');
      }
      
      if (mounted) {
        print('👤 CUSTOMER_FORM: Navigating back to previous page');
        Navigator.of(context).pop();
        print('✅ CUSTOMER_FORM: Navigation completed');
      }
    } catch (e, stackTrace) {
      print('❌ CUSTOMER_FORM: Customer creation/update FAILED: $e');
      print('❌ CUSTOMER_FORM: Stack trace: $stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save customer: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
              DropdownButtonFormField<int>(
                value: _selectedDuration,
                decoration: const InputDecoration(
                  labelText: 'Duration',
                  border: OutlineInputBorder(),
                ),
                items: _availableDurations.map((duration) {
                  return DropdownMenuItem<int>(
                    value: duration,
                    child: Text('$duration days'),
                  );
                }).toList(),
                onChanged: (duration) {
                  setState(() {
                    _selectedDuration = duration;
                    _calculateExpiryDate();
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a duration';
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
              // Slot automatically assigned - no user input needed
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _autoAssignedSlotNumber != null 
                        ? 'Slot $_autoAssignedSlotNumber will be automatically assigned'
                        : 'Slot will be automatically assigned',
                      style: TextStyle(color: Colors.blue[700], fontSize: 14),
                    ),
                  ],
                ),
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
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(widget.customer == null ? 'Add Customer' : 'Update Customer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

