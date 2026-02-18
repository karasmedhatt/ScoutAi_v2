import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../theme/app_colors.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _positionController = TextEditingController();
  final _clubController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _jerseyController = TextEditingController();
  final _countryController = TextEditingController();
  final _associationIdController = TextEditingController();
  final _certificationsController = TextEditingController();

  UserRole _selectedRole = UserRole.player;
  bool _obscurePassword = true;
  int _experience = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _clubController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _jerseyController.dispose();
    _countryController.dispose();
    _associationIdController.dispose();
    _certificationsController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    // الحل: استخدام validate() على الـ formKey
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final authCubit = context.read<AuthCubit>();

      final success = await authCubit.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phone: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        role: _selectedRole,
        experience: _experience,
        // Player fields
        height: _selectedRole == UserRole.player &&
                _heightController.text.isNotEmpty
            ? double.tryParse(_heightController.text)
            : null,
        weight: _selectedRole == UserRole.player &&
                _weightController.text.isNotEmpty
            ? double.tryParse(_weightController.text)
            : null,
        position: _selectedRole == UserRole.player
            ? _positionController.text.trim()
            : null,
        club: _selectedRole == UserRole.player
            ? _clubController.text.trim()
            : null,
        jerseyNumber: _selectedRole == UserRole.player &&
                _jerseyController.text.isNotEmpty
            ? int.tryParse(_jerseyController.text)
            : null,
        country: _selectedRole == UserRole.player
            ? _countryController.text.trim()
            : null,
        // Coach/Scout/Admin/Academy fields
        certifications: (_selectedRole == UserRole.coach ||
                    _selectedRole == UserRole.scout ||
                    _selectedRole == UserRole.academy) &&
                _certificationsController.text.isNotEmpty
            ? _certificationsController.text
                .split(',')
                .map((e) => e.trim())
                .toList()
            : null,
        associationId: (_selectedRole == UserRole.coach ||
                _selectedRole == UserRole.scout ||
                _selectedRole == UserRole.academy)
            ? _associationIdController.text.trim()
            : null,
      );

      if (success && mounted) {
        if (_selectedRole == UserRole.coach ||
            _selectedRole == UserRole.scout ||
            _selectedRole == UserRole.admin ||
            _selectedRole == UserRole.academy) {
          // Show admin approval message for professional roles
          String roleTitle = '';
          switch (_selectedRole) {
            case UserRole.coach:
              roleTitle = 'Coach';
              break;
            case UserRole.scout:
              roleTitle = 'Scout';
              break;
            case UserRole.admin:
              roleTitle = 'Admin';
              break;
            case UserRole.academy:
              roleTitle = 'Academy';
              break;
            default:
              roleTitle = 'Professional';
          }

          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Registration Submitted'),
              content: Text(
                'Your $roleTitle account has been created. '
                'An administrator will review your application shortly. You will be notified once approved.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    context.go('/home');
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        } else {
          context.go('/home');
        }
      }
    } else {
      // إذا كان النموذج غير صالح، يمكنك إظهار رسالة أو تنفيذ أي إجراء آخر
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the errors in the form'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoading;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey, // تأكد من ربط الـ key هنا
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),

                    // Logo
                    Center(
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 100,
                        fit: BoxFit.contain,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Role Selection
                    Text(
                      'I am a...',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),

                    // First row with Player, Coach, Scout
                    SegmentedButton<UserRole>(
                      segments: const [
                        ButtonSegment(
                          value: UserRole.player,
                          label: Text('Player'),
                          icon: Icon(Icons.sports_soccer),
                        ),
                        ButtonSegment(
                          value: UserRole.coach,
                          label: Text('Coach'),
                          icon: Icon(Icons.sports),
                        ),
                        ButtonSegment(
                          value: UserRole.scout,
                          label: Text('Scout'),
                          icon: Icon(Icons.search),
                        ),
                      ],
                      selected: {_selectedRole},
                      onSelectionChanged: (Set<UserRole> newSelection) {
                        setState(() {
                          _selectedRole = newSelection.first;
                        });
                      },
                      style: ButtonStyle(
                        backgroundColor:
                            MaterialStateProperty.resolveWith((states) {
                          if (states.contains(MaterialState.selected)) {
                            return AppColors.scoutAILime;
                          }
                          return AppColors.surfaceDark;
                        }),
                        foregroundColor:
                            MaterialStateProperty.resolveWith((states) {
                          if (states.contains(MaterialState.selected)) {
                            return AppColors.pureBlack;
                          }
                          return AppColors.textWhite;
                        }),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Second row with Admin and Academy
                    SegmentedButton<UserRole>(
                      segments: const [
                        ButtonSegment(
                          value: UserRole.admin,
                          label: Text('Admin'),
                          icon: Icon(Icons.admin_panel_settings),
                        ),
                        ButtonSegment(
                          value: UserRole.academy,
                          label: Text('Academy'),
                          icon: Icon(Icons.school),
                        ),
                      ],
                      selected: {_selectedRole},
                      onSelectionChanged: (Set<UserRole> newSelection) {
                        setState(() {
                          _selectedRole = newSelection.first;
                        });
                      },
                      style: ButtonStyle(
                        backgroundColor:
                            MaterialStateProperty.resolveWith((states) {
                          if (states.contains(MaterialState.selected)) {
                            return AppColors.scoutAILime;
                          }
                          return AppColors.surfaceDark;
                        }),
                        foregroundColor:
                            MaterialStateProperty.resolveWith((states) {
                          if (states.contains(MaterialState.selected)) {
                            return AppColors.pureBlack;
                          }
                          return AppColors.textWhite;
                        }),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Common Fields
                    Text(
                      'Basic Information',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name *',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email *',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password *',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Phone',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Experience Slider
                    Text(
                      'Years of Experience: $_experience',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    Slider(
                      value: _experience.toDouble(),
                      min: 0,
                      max: 30,
                      divisions: 30,
                      activeColor: AppColors.scoutAILime,
                      label: _experience.toString(),
                      onChanged: (value) {
                        setState(() {
                          _experience = value.toInt();
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Role-specific fields
                    if (_selectedRole == UserRole.player) ...[
                      Text(
                        'Player Details',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _positionController,
                        decoration: const InputDecoration(
                          labelText: 'Position *',
                          prefixIcon: Icon(Icons.assignment_outlined),
                          hintText: 'e.g., Forward, Midfielder, Defender',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your position';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _clubController,
                        decoration: const InputDecoration(
                          labelText: 'Club',
                          prefixIcon: Icon(Icons.shield_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _heightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Height (cm)',
                                prefixIcon: Icon(Icons.height),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _weightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Weight (kg)',
                                prefixIcon: Icon(Icons.fitness_center),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _jerseyController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Jersey Number',
                                prefixIcon: Icon(Icons.confirmation_number),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _countryController,
                              decoration: const InputDecoration(
                                labelText: 'Country',
                                prefixIcon: Icon(Icons.flag),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (_selectedRole != UserRole.player) ...[
                      Text(
                        () {
                          switch (_selectedRole) {
                            case UserRole.coach:
                              return 'Coach Details';
                            case UserRole.scout:
                              return 'Scout Details';
                            case UserRole.admin:
                              return 'Admin Details';
                            case UserRole.academy:
                              return 'Academy Details';
                            default:
                              return 'Professional Details';
                          }
                        }(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _associationIdController,
                        decoration: InputDecoration(
                          labelText: _selectedRole == UserRole.admin
                              ? 'Organization ID'
                              : 'Association ID *',
                          prefixIcon: const Icon(Icons.badge_outlined),
                          hintText: _selectedRole == UserRole.academy
                              ? 'e.g., Academy-EG-5678'
                              : 'e.g., UEFA-DE-1234',
                        ),
                        validator: (value) {
                          if (_selectedRole == UserRole.admin) {
                            // Admin doesn't require this field
                            return null;
                          }
                          if (value == null || value.isEmpty) {
                            return 'Please enter your ${_selectedRole == UserRole.academy ? 'academy' : 'association'} ID';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _certificationsController,
                        decoration: const InputDecoration(
                          labelText: 'Certifications',
                          prefixIcon: Icon(Icons.card_membership),
                          hintText: 'Separate multiple with commas',
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.warning),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.warning),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Your account will require admin approval before activation.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: AppColors.warning,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 32),

                    // Register Button - الحل هنا
                    ElevatedButton(
                      onPressed: isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.pureBlack,
                              ),
                            )
                          : const Text('Create Account'),
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: () {
                        context.go('/login');
                      },
                      child: const Text('Already have an account? Sign in'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
