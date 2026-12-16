import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'session_providers.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  bool _isSigningIn = false;
  String? _error;

  Future<void> _signIn() async {
    setState(() {
      _isSigningIn = true;
      _error = null;
    });
    try {
      final profile = await ref
          .read(sessionRepositoryProvider)
          .signInWithGoogle();
      if (!mounted) return;
      if (profile == null) {
        setState(() => _isSigningIn = false);
        return;
      }
      ref
        ..invalidate(currentUserProvider)
        ..invalidate(readingHistoryProvider)
        ..invalidate(bookmarksProvider);
      context.pop();
    } on DioException catch (error) {
      if (!mounted) return;
      final responseMessage = error.response?.data;
      final errorBody = responseMessage is Map<String, dynamic>
          ? responseMessage['error']
          : null;
      setState(() {
        _error =
            errorBody is Map<String, dynamic> && errorBody['message'] is String
            ? errorBody['message'] as String
            : 'Could not connect to the account service.';
        _isSigningIn = false;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isSigningIn = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _isSigningIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_circle_outlined, size: 64),
              const SizedBox(height: 16),
              Text(
                'Sync your reading across devices',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                onPressed: _isSigningIn ? null : _signIn,
                icon: _isSigningIn
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.login),
                label: Text(
                  _isSigningIn ? 'Signing in…' : 'Continue with Google',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
