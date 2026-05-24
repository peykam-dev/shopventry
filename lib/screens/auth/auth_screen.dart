import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../provider/auth_provider.dart';
import 'otp_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String _completePhoneNumber = '';

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  colorScheme.primary.withOpacity(0.8),
                  colorScheme.secondary.withOpacity(0.9),
                ],
              ),
            ),
          ),
          // Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo / Icon
                      Hero(
                        tag: 'logo',
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white30, width: 2),
                          ),
                          child: const Icon(
                            Icons.inventory_2_rounded,
                            size: 80,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Text(
                        'ShopVentry',
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'manage_inventory_slogan'.tr(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 60),
                      _buildPhoneInput(authProvider),
                      const SizedBox(height: 30),

                      Row(
                        children: [
                          const Expanded(child: Divider(color: Colors.white38)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'or'.tr(),
                              style: const TextStyle(color: Colors.white60),
                            ),
                          ),
                          const Expanded(child: Divider(color: Colors.white38)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      // Social Login Section
                      _buildSocialButton(
                        icon: FontAwesomeIcons.google,
                        label: 'continue_with_google'.tr(),
                        onPressed: () async {
                          await authProvider.signInWithGoogle();
                          if (authProvider.isLoggedIn && mounted) {
                            Navigator.of(context).pushReplacementNamed('/home');
                          }
                        },
                        color: Colors.white,
                        textColor: Colors.black87,
                      ),
                      if (Theme.of(context).platform !=
                          TargetPlatform.android) ...[
                        const SizedBox(height: 16),
                        _buildSocialButton(
                          icon: FontAwesomeIcons.apple,
                          label: 'continue_with_apple'.tr(),
                          onPressed: () => authProvider.signInWithApple(),
                          color: Colors.black,
                          textColor: Colors.white,
                        ),
                      ],

                      // Divider

                      // Phone Input Section
                      const SizedBox(height: 40),
                      if (authProvider.error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.redAccent.withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            authProvider.error ?? '...',
                            style: const TextStyle(color: Colors.white),
                            textAlign: TextAlign.center,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Loading Overlay
          if (authProvider.isLoading)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color color,
    required Color textColor,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: FaIcon(icon, size: 20, color: textColor),
        label: Text(
          label,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneInput(AuthProvider authProvider) {
    return Column(
      children: [
        IntlPhoneField(
          controller: _phoneController,
          decoration: InputDecoration(
            hintText: 'phone_number'.tr(),
            hintStyle: const TextStyle(color: Colors.white60),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
            counterText: '',
          ),
          initialCountryCode: 'US', // Set to a sensible default or dynamic
          onChanged: (phone) {
            _completePhoneNumber = phone.completeNumber;
          },
          style: const TextStyle(color: Colors.white),
          dropdownIcon: const Icon(Icons.arrow_drop_down, color: Colors.white),
          dropdownTextStyle: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: _sendOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 5,
              shadowColor: Colors.black26,
            ),
            child: Text(
              'continue'.tr(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
        ),
      ],
    );
  }

  void _sendOTP() {
    if (_completePhoneNumber.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('invalid_phone'.tr())));
      return;
    }

    final authProvider = context.read<AuthProvider>();
    authProvider.verifyPhoneNumber(
      phoneNumber: _completePhoneNumber,
      codeSent: (String vid, int? resendToken) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OTPScreen(
              verificationId: vid,
              phoneNumber: _completePhoneNumber,
            ),
          ),
        );
      },
      verificationFailed: (String error) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      },
    );
  }
}
