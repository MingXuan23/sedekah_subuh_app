import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:prim_derma_app/bloc/auth/login/login_bloc.dart';
import 'package:prim_derma_app/models/user.dart';
import 'package:prim_derma_app/pages/auth/register_page.dart';
import 'package:prim_derma_app/repo/env_variable.dart';
import 'package:prim_derma_app/widget/prim_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // Form is valid, proceed with login
      BlocProvider.of<LoginBloc>(context).add(
        LoginRequested(
          email: _emailController.text,
          password: _passwordController.text,
        ),
      );
    }
  }

  void openPrimWeb() async {
    await launchUrl(Uri.parse(PRIM_DERMA_URL));
  }

  @override
  void initState() {
    super.initState();
    initialiseForm();
  }

  void initialiseForm() async {
    var email = await User.retrieveEmail();
    _emailController.text = email ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Container(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 20.0),
                              child: Image.asset(
                                'lib/assets/sedekahsubuh_logo.png',
                                width: 180,
                                height: 180,
                              ),
                            ),
                            Text(
                              'SELAMAT KEMBALI',
                              textAlign: TextAlign.center,
                              style: tt.titleLarge,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(0.0, 4, 0, 16),
                              child: Text(
                                'Mulakan pagi dengan kebaikan',
                                textAlign: TextAlign.center,
                                style: tt.headlineSmall!.copyWith(height: 1),
                              ),
                            ),
                            const SizedBox(height: 12),
                            PrimTextField(
                              controller: _emailController,
                              field: 'Emel/IC No',
                              hintText: 'Masukkan emel atau IC anda',
                              icon: Icons.email,
                              inputType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 4),
                            PrimTextField(
                              controller: _passwordController,
                              field: 'Kata Laluan',
                              hintText: 'Masukkan kata laluan anda',
                              icon: Icons.lock,
                              inputType: TextInputType.visiblePassword,
                              isObscureText: true,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                                onPressed: _submitForm,
                                child: const Text('Log Masuk')),
                            const SizedBox(height: 8),
                            OutlinedButton(
                                onPressed: openPrimWeb,
                                child: const Text('Teruskan Dalam Web')),
                            Align(
                              child: TextButton(
                                onPressed: () async {
                                  FocusManager.instance.primaryFocus?.unfocus();

                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            const RegisterPage()),
                                  );
                                  if (!mounted) return;
                                  initialiseForm();
                                },
                                child: const Text.rich(
                                  TextSpan(
                                    style:
                                        TextStyle(fontWeight: FontWeight.w300),
                                    children: [
                                      TextSpan(text: 'Belum ada akaun? '),
                                      TextSpan(
                                        text: 'Daftar',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
