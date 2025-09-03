import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:account_manager/core/constants/enums.dart';
import 'package:account_manager/domain/entities/account_entity.dart';
import 'package:account_manager/domain/entities/platform_entity.dart';
import 'package:account_manager/presentation/providers/account_provider.dart';
import 'package:account_manager/core/services/platform_service.dart';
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
  late TextEditingController _loginInstructionsController;
  late TextEditingController _notesController;

  AccountType _selectedAccountType = AccountType.private;
  int _maxCustomers = 8;
  DateTime? _purchaseDate;
  DateTime? _expiryDate;
  PlatformEntity? _selectedPlatform;
  List<PlatformEntity> _availablePlatforms = [];

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.account?.email);
    _purchaseDate = widget.account?.purchaseDate;
    _expiryDate = widget.account?.expiryDate;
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
    
    _loadPlatforms();
  }
  
  Future<void> _loadPlatforms() async {
    try {
      final platforms = await PlatformService.getPlatforms();
      setState(() {
        _availablePlatforms = platforms;
        // If editing and current platform is not in the list, try to find it
        if (_selectedPlatform != null) {
          final matchingPlatform = platforms.firstWhere(
            (p) => p.id == _selectedPlatform!.id,
            orElse: () => _selectedPlatform!,
          );
          _selectedPlatform = matchingPlatform;
        }
      });
    } catch (e) {
      print('Error loading platforms: $e');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _purchaseDateController.dispose();
    _expiryDateController.dispose();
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
    print('💳 ACCOUNT_FORM: _submitForm called');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ ACCOUNT_FORM: Form validation failed');
      return;
    }
    
    print('💳 ACCOUNT_FORM: Form validation passed');
    print('💳 ACCOUNT_FORM: Email: ${_emailController.text}');
    print('💳 ACCOUNT_FORM: Account Type: $_selectedAccountType');
    print('💳 ACCOUNT_FORM: Platform: ${_selectedPlatform?.name ?? 'None'}');
    print('💳 ACCOUNT_FORM: Total amount will be calculated from customers');

    final accountNotifier = ref.read(accountNotifierProvider.notifier);
    print('💳 ACCOUNT_FORM: Account notifier retrieved');

    try {
      if (widget.account == null) {
        print('💳 ACCOUNT_FORM: Creating NEW account...');
        // Create new account
        await accountNotifier.createAccount(
          email: _emailController.text,
          accountType: _selectedAccountType,
          purchaseDate: _purchaseDate!,
          expiryDate: _expiryDate!,
          totalAmount: 0.0, // Will be calculated from customers
          platform: _selectedPlatform,
          maxCustomers: _selectedAccountType == AccountType.shared ? _maxCustomers : null,
          loginInstructions: _loginInstructionsController.text.isEmpty ? null : _loginInstructionsController.text,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );
        print('✅ ACCOUNT_FORM: Account creation call completed');
      } else {
        print('💳 ACCOUNT_FORM: Updating EXISTING account...');
        // Update existing account
        final updatedAccount = widget.account!.copyWith(
          email: _emailController.text,
          platform: _selectedPlatform,
          accountType: _selectedAccountType,
          purchaseDate: _purchaseDate!,
          expiryDate: _expiryDate!,
          totalAmount: 0.0, // Will be calculated from customers
          maxCustomers: _selectedAccountType == AccountType.shared ? _maxCustomers : null,
          loginInstructions: _loginInstructionsController.text.isEmpty ? null : _loginInstructionsController.text,
          notes: _notesController.text.isEmpty ? null : _notesController.text,
        );
        await accountNotifier.updateAccount(updatedAccount);
        print('✅ ACCOUNT_FORM: Account update call completed');
      }
      
      // Show success message and wait a moment for state to update
      if (mounted) {
        print('💳 ACCOUNT_FORM: Showing success message');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.account == null ? 'Account created successfully!' : 'Account updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        print('💳 ACCOUNT_FORM: Waiting 500ms for provider state update...');
        // Wait a moment for the provider state to update
        await Future.delayed(const Duration(milliseconds: 500));
        
        print('💳 ACCOUNT_FORM: Navigating back to accounts list');
        Navigator.of(context).pop();
        print('💳 ACCOUNT_FORM: Navigation completed');
      }
    } catch (e, stackTrace) {
      print('❌ ACCOUNT_FORM: Account creation/update FAILED: $e');
      print('❌ ACCOUNT_FORM: Stack trace: $stackTrace');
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
                  ..._availablePlatforms.map((platform) {
                    return DropdownMenuItem<PlatformEntity>(
                      value: platform,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            platform.iconValue ?? '📱',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(platform.name)),
                        ],
                      ),
                    );
                  }).toList(),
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

