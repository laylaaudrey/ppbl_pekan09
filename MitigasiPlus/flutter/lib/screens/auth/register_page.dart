import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'profile_setup_page.dart';
import '../../theme/app_theme.dart';
import '../../widgets/brand_header.dart';
import '../../widgets/brand_title.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'login_page.dart';
import '../main_navigation.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

/// Formatter nomor telepon:
/// - hanya angka
/// - digit pertama harus 0
/// - digit kedua harus 8
/// - maksimal 13 digit
class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String value = newValue.text;

    // Hanya angka
    value = value.replaceAll(RegExp(r'[^0-9]'), '');

    // Maksimal 13 digit
    if (value.length > 13) {
      value = value.substring(0, 13);
    }

    // Jika baru mengetik digit pertama,
    // hanya boleh 0.
    if (value.isNotEmpty && value[0] != '0') {
      value = '';
    }

    // Jika sudah ada digit kedua,
    // wajib 8.
    if (value.length >= 2 && value[1] != '8') {
      value = value.substring(0, 1);
    }

    return TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(
        offset: value.length,
      ),
    );
  }
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _phoneSecondaryController = TextEditingController();
  final _addressController = TextEditingController();

  bool _showSecondPhone = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider =
          Provider.of<AuthProvider>(context, listen: false);

      if (authProvider.isAuthenticated) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavigation(),
          ),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _phoneSecondaryController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider =
        Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
      phone: _phoneController.text.trim(),
      phoneSecondary: _showSecondPhone &&
              _phoneSecondaryController.text.trim().isNotEmpty
          ? _phoneSecondaryController.text.trim()
          : null,
      address: _addressController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registrasi berhasil!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const ProfileSetupPage(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Registrasi gagal',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String? _validatePhone(
    String? value, {
    bool required = false,
  }) {
    final phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      if (required) {
        return 'Nomor telepon wajib diisi';
      }

      return null;
    }

    // Hanya angka
    if (!RegExp(r'^[0-9]+$').hasMatch(phone)) {
      return 'Nomor telepon hanya boleh berisi angka';
    }

    // Harus diawali 08
    if (!phone.startsWith('08')) {
      return 'Nomor telepon harus diawali 08';
    }

    // Minimal 10 digit
    if (phone.length < 10) {
      return 'Nomor telepon minimal 10 digit';
    }

    // Maksimal 13 digit
    if (phone.length > 13) {
      return 'Nomor telepon maksimal 13 digit';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return PopScope(
      canPop: !authProvider.isAuthenticated,
      onPopInvokedWithResult: (didPop, result) {
        if (authProvider.isAuthenticated && !didPop) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const MainNavigation(),
            ),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const BrandTitle(),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (!authProvider.isAuthenticated) {
                Navigator.pop(context);
              } else {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MainNavigation(),
                  ),
                  (route) => false,
                );
              }
            },
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandHeader(
                    showBrand: false,
                    title: 'Buat akun baru',
                    subtitle:
                        'Isi data diri Anda untuk mulai menerima informasi dan peringatan.',
                  ),

                  const SizedBox(height: 32),

                  _buildSectionTitle('Informasi Akun'),

                  const SizedBox(height: 12),

                  // USERNAME
                  _buildTextField(
                    controller: _nameController,
                    label: 'Username',
                    hint: 'Masukkan username',
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Username tidak boleh kosong';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // EMAIL
                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    hint: 'nama@email.com',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Email tidak boleh kosong';
                      }

                      final email = value.trim();

                      final emailRegex = RegExp(
                        r'^[\w.-]+@([\w-]+\.)+[\w-]{2,}$',
                      );

                      if (!emailRegex.hasMatch(email)) {
                        return 'Email tidak valid';
                      }

                      final emailLower = email.toLowerCase();
                      if (emailLower.endsWith('@mitigasi.plus')) {
                        return 'Domain @mitigasi.plus khusus Admin BPBD dan tidak dapat digunakan untuk registrasi masyarakat.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // INFORMASI KONTAK
                  _buildSectionTitle('Informasi Kontak'),

                  const SizedBox(height: 12),

                  // NOMOR TELEPON 1
                  _buildTextField(
                    controller: _phoneController,
                    label: 'Nomor Telepon 1',
                    hint: '08xxxxxxxxxx',
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      PhoneNumberFormatter(),
                    ],
                    validator: (value) =>
                        _validatePhone(
                      value,
                      required: true,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // NOMOR TELEPON 2
                  if (_showSecondPhone) ...[
                    _buildTextField(
                      controller:
                          _phoneSecondaryController,
                      label: 'Nomor Telepon 2 (Opsional)',
                      hint: '08xxxxxxxxxx',
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        PhoneNumberFormatter(),
                      ],
                      validator: (value) =>
                          _validatePhone(value),
                    ),

                    const SizedBox(height: 8),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _showSecondPhone = false;
                            _phoneSecondaryController
                                .clear();
                          });
                        },
                        child: const Text(
                          'Hapus Nomor Kedua',
                          style: TextStyle(
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _showSecondPhone = true;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.primary,
                        ),
                      ),
                      child: Text(
                        '+ Tambah Nomor Telepon',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // INFORMASI LOKASI
                  _buildSectionTitle(
                    'Informasi Lokasi',
                  ),

                  const SizedBox(height: 12),

                  // ALAMAT
                  _buildTextField(
                    controller: _addressController,
                    label: 'Alamat',
                    hint: 'Ketik alamat lengkap Anda',
                    keyboardType:
                        TextInputType.multiline,
                    textInputAction:
                        TextInputAction.newline,
                    maxLines: 3,
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Alamat tidak boleh kosong';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  // KEAMANAN AKUN
                  _buildSectionTitle(
                    'Keamanan Akun',
                  ),

                  const SizedBox(height: 12),

                  // PASSWORD
                  _buildPasswordField(
                    controller: _passwordController,
                    label: 'Password',
                    hint:
                        'Masukkan password (min. 8 karakter)',
                    obscureText: _obscurePassword,
                    onToggleVisibility: () {
                      setState(() {
                        _obscurePassword =
                            !_obscurePassword;
                      });
                    },
                    textInputAction:
                        TextInputAction.next,
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Password tidak boleh kosong';
                      }

                      if (value.length < 8) {
                        return 'Password minimal 8 karakter';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  // KONFIRMASI PASSWORD
                  _buildPasswordField(
                    controller:
                        _confirmPasswordController,
                    label: 'Konfirmasi Password',
                    hint:
                        'Masukkan ulang password',
                    obscureText:
                        _obscureConfirmPassword,
                    onToggleVisibility: () {
                      setState(() {
                        _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                      });
                    },
                    textInputAction:
                        TextInputAction.done,
                    validator: (value) {
                      if (value == null ||
                          value.isEmpty) {
                        return 'Konfirmasi password tidak boleh kosong';
                      }

                      if (value !=
                          _passwordController.text) {
                        return 'Password tidak cocok';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  // DAFTAR
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          authProvider.isLoading
                              ? null
                              : _handleRegister,
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primary,
                        foregroundColor: Colors.white,
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: authProvider.isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<
                                        Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Daftar',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // LOGIN
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [
                      Text(
                        'Sudah punya akun? ',
                        style: TextStyle(
                          color:
                              AppColors.textMuted,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const LoginPage(),
                            ),
                          );
                        },
                        child: Text(
                          'Masuk',
                          style: TextStyle(
                            color:
                                AppColors.primary,
                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      autovalidateMode:
          AutovalidateMode.onUserInteraction,
      controller: controller,
      keyboardType: keyboardType,
      textInputAction:
          textInputAction ?? TextInputAction.next,
      inputFormatters: inputFormatters,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderStrong,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderStrong,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      validator: validator,
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      autovalidateMode:
          AutovalidateMode.onUserInteraction,
      controller: controller,
      obscureText: obscureText,
      textInputAction:
          textInputAction ?? TextInputAction.next,
      onFieldSubmitted: (_) {
        if (textInputAction ==
            TextInputAction.done) {
          _handleRegister();
        }
      },
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixIcon: TextButton(
          onPressed: onToggleVisibility,
          child: Text(
            obscureText
                ? 'Tampilkan'
                : 'Sembunyikan',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
            ),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderStrong,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.borderStrong,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      validator: validator,
    );
  }
}
