import 'package:beauty_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _phone;
  late final String _originalPhone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    _firstName =  TextEditingController(text: user?.firstName ?? '');
    _lastName =  TextEditingController(text: user?.lastName ?? '');
    _phone =  TextEditingController(text: user?.phone ?? '');
    _originalPhone =  user?.phone ?? '';
    
  }


  @override
  void dispose(){
    _firstName.dispose();
    _lastName.dispose();
    _phone.dispose();
    super.dispose();
  }


  Future<void> _save() async{
    if(!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving =  true;
    });

    final phone =  _phone.text.replaceAll(' ', '');
    final failure =  await ref.read(authNotifierProvider.notifier).updateProfile(firstName: _firstName.text.trim(), lastName: _lastName.text.trim(), phone: phone);
    if(!mounted) return;

    if(failure != null){
      setState(() {
        _saving =  false;
      });
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(phone !=  _originalPhone ? 'Profile updated.Please verify your new phone number' : 'Profile updated')));
    context.pop();
  }
  



  @override
  Widget build(BuildContext context) {
    final email = ref.watch(currentUserProvider)?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _firstName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'First name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'First name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastName,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Last Name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Last name is required' : null,
              ),
              const SizedBox(height: 16,),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  final p = (v ?? '').replaceAll(' ', '');
                  if(p.isEmpty) return  'Phone is required ';
                  return RegExp(r'^(\+?254|0)[17]\d{8}$').hasMatch(p) ? null : 'Enter a valid Kenyan number, e.g. 0712345678';
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: email,
                enabled: false,
                decoration: const InputDecoration(labelText: 'Email', helperText: "Email can't be changed here"),
              ),
              const SizedBox(height: 24,),
            
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2,),
                ) :  const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}