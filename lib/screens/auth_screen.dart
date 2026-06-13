import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/app_colors.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _loading = false;
  String? _error;

  String _generateNonce([int length = 32]) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final rng = Random.secure();
    return List.generate(length, (_) => chars[rng.nextInt(chars.length)]).join();
  }

  String _sha256(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }

  Future<void> _signInWithApple() async {
    setState(() { _loading = true; _error = null; });
    try {
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256(rawNonce);

      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email],
        nonce: hashedNonce,
      );

      final idToken = credential.identityToken;
      if (idToken == null) throw Exception('Apple 登录未返回 token');

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.apple,
        idToken: idToken,
        nonce: rawNonce,
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      // 用户取消登录时不显示错误
      if (!e.toString().contains('canceled') &&
          !e.toString().contains('cancelled')) {
        setState(() => _error = '登录失败，请重试');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signInWithEmail() async {
    final emailCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: const Text('邮箱登录', style: TextStyle(color: AppColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('输入邮箱，我们会发送一个登录链接',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'your@email.com',
                hintStyle: const TextStyle(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.cardBorder)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.accent)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary))),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
            child: const Text('发送', style: TextStyle(color: AppColors.accent))),
        ],
      ),
    );

    if (confirmed != true || emailCtrl.text.trim().isEmpty) return;

    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        email: emailCtrl.text.trim(),
        emailRedirectTo: 'io.supabase.quittracker://login-callback',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('📧 登录链接已发送，请查收邮件'),
            backgroundColor: AppColors.cardBg,
          ),
        );
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Logo
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [AppColors.accent, Color(0xFFCC2233)],
                  ),
                  boxShadow: [
                    BoxShadow(color: AppColors.accent.withValues(alpha: 0.4),
                      blurRadius: 40, spreadRadius: 5),
                  ],
                ),
                child: const Center(child: Text('😤', style: TextStyle(fontSize: 48))),
              ),
              const SizedBox(height: 24),
              const Text('今天也想离职', style: TextStyle(
                color: AppColors.textPrimary, fontSize: 28, fontWeight: FontWeight.bold,
              )),
              const SizedBox(height: 8),
              const Text('记录每一个想逃跑的日子', style: TextStyle(
                color: AppColors.textSecondary, fontSize: 15,
              )),
              const Spacer(flex: 2),

              // Error message
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                  ),
                  child: Text(_error!, style: const TextStyle(
                    color: AppColors.accent, fontSize: 13,
                  )),
                ),
                const SizedBox(height: 16),
              ],

              if (_loading)
                const Center(child: CircularProgressIndicator(color: AppColors.accent))
              else ...[
                // Apple 登录仅 iOS 显示
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: SignInWithAppleButton(
                      onPressed: _signInWithApple,
                      style: SignInWithAppleButtonStyle.black,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                // 邮箱登录（全平台）
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _signInWithEmail,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.cardBorder),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: const Text('📧  邮箱登录', style: TextStyle(
                      color: AppColors.textPrimary, fontSize: 15,
                    )),
                  ),
                ),
              ],
              const Spacer(),

              const Text('登录即代表同意用户协议与隐私政策\n数据仅用于个人记录，完全隐私',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11, height: 1.6),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
