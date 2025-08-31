import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:intl/intl.dart';

/// Form page for creating or editing an account
class AccountFormPage extends ConsumerStatefulWidget {
  /// Creates an account form page
  const AccountFormPage({super.key, this.account});

  /// Optional account to edit. If null, a new account will be created.
  final AccountEntity? account;

  @override
  ConsumerState<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends ConsumerState<AccountFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  late TextEditingController _purchaseDateController;
  late TextEditingController _expiryDateController;
  late TextEditingController _totalAmountController;
  late TextEditingController _loginInstructionsController;
  late TextEditingController _notesController;

  AccountType _selectedAccountType = AccountType.private;
  int _maxCustomers = 8;
  DateTime? _purchaseDate;
  DateTime? _expiryDate;
  PlatformEntity? _selectedPlatform;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.account?.email);
    _purchaseDate = widget.account?.purchaseDate;
    _expiryDate = widget.account?.expiryDate;
    _totalAmountController = TextEditingController(
        text: widget.account?.totalAmount.toStringAsFixed(2));
    _loginInstructionsController = TextEditingController(
        text: widget.account?.loginInstructions);
    _notesController = TextEditingController(text: widget.account?.notes);

    if (widget.account != null) {
      _selectedAccountType = widget.account!.accountType;
      _maxCustomers = widget.account!.maxCustomers;
      _selectedPlatform = widget.account!.platform;
    }

    _purchaseDateController = TextEditingController(
      text: _purchaseDate != null
          ? DateFormat("yyyy-MM-dd").format(_purchaseDate!)
          : "",
    );
    _expiryDateController = TextEditingController(
      text: _expiryDate != null
          ? DateFormat("yyyy-MM-dd").format(_expiryDate!)
          : "",
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _purchaseDateController.dispose();
    _expiryDateController.dispose();
    _totalAmountController.dispose();
    _loginInstructionsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isPurchaseDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: (isPurchaseDate ? _purchaseDate : _expiryDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        if (isPurchaseDate) {
          _purchaseDate = picked;
          _purchaseDateController.text = DateFormat("yyyy-MM-dd").format(picked);
        } else {
          _expiryDate = picked;
          _expiryDateController.text = DateFormat("yyyy-MM-dd").format(picked);
        }
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final accountNotifier = ref.read(accountNotifierProvider.notifier);

    try {
      if (widget.account == null) {
        // Create new account
        await accountNotifier.createAccount(
          email: _emailController.text,
          accountType: _selectedAccountType,
          purchaseDate: _purchaseDate!,
          expiryDate: _expiryDate!,
          totalAmount: double.parse(_totalAmountController.text),
          platform: _selectedPlatform,
          maxCustomers: _selectedAccountType == AccountType.shared ? _maxCustomers : null,
          loginInstructions: _loginInstructionsController.text.isEmpty ? null : _loginInstructionsController.text,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );
      } else {
        // Update existing account
        final updatedAccount = widget.account!.copyWith(
          email: _emailController.text,
          platform: _selectedPlatform,
          accountType: _selectedAccountType,
          purchaseDate: _purchaseDate!,
          expiryDate: _expiryDate!,
          totalAmount: double.parse(_totalAmountController.text),
          maxCustomers: _selectedAccountType == AccountType.shared ? _maxCustomers : null,
          loginInstructions: _loginInstructionsController.text.isEmpty ? null : _loginInstructionsController.text,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );
        await accountNotifier.updateAccount(updatedAccount);
      }
      
      // Show success message and wait a moment for state to update
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.account == null ? 'Account created successfully!' : 'Account updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Wait a moment for the provider state to update
        await Future.delayed(const Duration(milliseconds: 500));
        
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save account: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountState = ref.watch(accountNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account == null ? 'Create Account' : 'Edit Account'),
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
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Account Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<AccountType>(
                value: _selectedAccountType,
                decoration: const InputDecoration(
                  labelText: 'Account Type',
                  border: OutlineInputBorder(),
                ),
                items: AccountType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (type) {
                  setState(() {
                    _selectedAccountType = type!;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<PlatformEntity?>(
                value: _selectedPlatform,
                decoration: const InputDecoration(
                  labelText: 'Platform (Optional)',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<PlatformEntity?>(
                    value: null,
                    child: Text('Select Platform'),
                  ),
                  DropdownMenuItem<PlatformEntity>(
                    value: PlatformEntity(
                      id: '1',
                      name: 'Netflix',
                      description: 'Streaming service',
                      iconType: IconType.emoji,
                      colorHex: '#E50914',
                    ),
                    child: const Text('Netflix'),
                  ),
                  DropdownMenuItem<PlatformEntity>(
                    value: PlatformEntity(
                      id: '2',
                      name: 'Spotify',
                      description: 'Music streaming service',
                      iconType: IconType.emoji,
                      colorHex: '#1DB954',
                    ),
                    child: const Text('Spotify'),
                  ),
                  DropdownMenuItem<PlatformEntity>(
                    value: PlatformEntity(
                      id: '3',
                      name: 'Disney+',
                      description: 'Disney streaming service',
                      iconType: IconType.emoji,
                      colorHex: '#113CCF',
                    ),
                    child: const Text('Disney+'),
                  ),
                  DropdownMenuItem<PlatformEntity>(
                    value: PlatformEntity(
                      id: '4',
                      name: 'Prime Video',
                      description: 'Amazon streaming service',
                      iconType: IconType.emoji,
                      colorHex: '#00A8E1',
                    ),
                    child: const Text('Prime Video'),
                  ),
                  DropdownMenuItem<PlatformEntity>(
                    value: PlatformEntity(
                      id: '5',
                      name: 'YouTube Premium',
                      description: 'YouTube premium service',
                      iconType: IconType.emoji,
                      colorHex: '#FF0000',
                    ),
                    child: const Text('YouTube Premium'),
                  ),
                ],
                onChanged: (platform) {
                  setState(() {
                    _selectedPlatform = platform;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedAccountType == AccountType.shared)
                TextFormField(
                  initialValue: _maxCustomers.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max Customers (for Shared Account)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter max customers';
                    }
                    final int? customers = int.tryParse(value);
                    if (customers == null || customers < 1 || customers > 8) {
                      return 'Must be between 1 and 8';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    _maxCustomers = int.tryParse(value) ?? 8;
                  },
                ),
              if (_selectedAccountType == AccountType.shared)
                const SizedBox(height: 16),
              TextFormField(
                controller: _purchaseDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Purchase Date',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context, true),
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
                controller: _expiryDateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Expiry Date',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: () => _selectDate(context, false),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select an expiry date';
                  }
                  if (_purchaseDate != null && _expiryDate != null && _expiryDate!.isBefore(_purchaseDate!)) {
                    return 'Expiry date cannot be before purchase date';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Amount',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter total amount';
                  }
                  if (double.tryParse(value) == null || double.parse(value) < 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _loginInstructionsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Login Instructions (Optional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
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
                  onPressed: accountState.isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: accountState.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(widget.account == null ? 'Create Account' : 'Update Account'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

