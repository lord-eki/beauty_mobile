import 'dart:async';

import 'package:beauty_app/core/errors/failures.dart';
import 'package:beauty_app/core/router/app_router.dart';
import 'package:beauty_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _otpController = TextEditingController();
  Timer? _timer;
  bool? _loading =  false;
  int _cooldown = 0;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  String _messageFor(Failure f){
    if(f is ValidationFailure){
      final otp = f.errors['otp'];
      if(otp != null && otp.isNotEmpty) return otp.first;
    }

    return  f.message;
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if(code.length != 6){
      setState(() => _error = "Enter the 6-digit code");
      return;
    }

    setState(() {
      _loading =  true;
      _error = null;
    });

    final failure = await ref.read(authNotifierProvider.notifier).verifyPhone(phone: widget.phone, otp: code);
    if(!mounted) return;

    if(failure != null){
      setState(() {
        _loading =  false;
        _error = _messageFor(failure);
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Phone number verified")));
    if(context.canPop()){
      context.pop();
    }else{
      context.go(AppRoutes.home);
    }
  }

  Future<void> _resend() async{
    if(_cooldown > 0 || _loading!) return;
    final failure =  await ref.read(authNotifierProvider.notifier).resendOtp(phone: widget.phone);
    if(!mounted) return;

    if(failure != null){
      setState(()=> _error = failure.message);
      return;
    }

    setState(() {
      _error = null;
      _cooldown = 30;
    });

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (t){
      if(!mounted) return t.cancel();
      setState(() => _cooldown--);
      if(_cooldown <= 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text("Enter the 6-digit code sent to ${widget.phone}",
          style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            autofocus: true,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 10,fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              counterText: '',
              hintText: '------',
              errorText: _error
            ),
            onChanged: (v){
              if(_error != null) setState(() => _error = null);
              if(v.length == 6) _verify();
            },
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _loading! ? null : _verify,
            child: _loading! ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2,),
            ) : const Text('Verify'),
          ),
          TextButton(
            onPressed: _cooldown > 0 ? null : _resend,
            child: Text(_cooldown > 0 ? 'Resend code in ${_cooldown}s' : 'Resend code'),
          ),
        ],
      ),
    );
  }
}