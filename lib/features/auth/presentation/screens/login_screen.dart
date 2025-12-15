import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../providers/providers.dart';
import '../../../shared/shared.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
          body: GeometricalBackground(
              child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(
              height: 80, // todo: aquí iba 80 que colocó Fernando originalmente
            ),
            // Icon Banner
            const Icon(
              Icons.production_quantity_limits_rounded,
              color: Colors.white,
              size: 100,
            ),
            const SizedBox(height: 80),

            Container(
              height: size.height - 260, // 80 los dos sizebox y 100 el ícono
              decoration: BoxDecoration(
                color: scaffoldBackgroundColor,
                borderRadius:
                    const BorderRadius.only(topLeft: Radius.circular(100)),
              ),
              child: const _LoginForm(),
            )
          ],
        ),
      ))),
    );
  }
}

class _LoginForm extends ConsumerWidget {
  const _LoginForm();

  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginForm = ref.watch(loginFormProvider);
    final isLoading = loginForm.isPosting;

    ref.listen(authProvider, (previous, state) {
      if (state.errorMessage.isNotEmpty) {
        showSnackbar(context, state.errorMessage);
      }
    });

    final textStyles = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Column(
            spacing: 40,
            children: [
              Text('Login', style: textStyles.titleLarge),
              Column(
                spacing: 20,
                children: [
                  CustomTextFormField(
                    label: 'Correo',
                    keyboardType: TextInputType.emailAddress,
                    onChanged:
                        ref.read(loginFormProvider.notifier).onEmailChange,
                    errorMessage: loginForm.isFormPosted
                        ? loginForm.email.errorMessage
                        : null,
                  ),
                  CustomTextFormField(
                    label: 'Contraseña',
                    obscureText: true,
                    onChanged:
                        ref.read(loginFormProvider.notifier).onPasswordChange,
                    errorMessage: loginForm.isFormPosted
                        ? loginForm.password.errorMessage
                        : null,
                    onFieldSubmitted: (_) {
                      ref.read(loginFormProvider.notifier).onFormSubmit();
                    },
                  ),
                ],
              ),
              if (!isLoading)
                SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: CustomFilledButton(
                      text: 'Ingresar',
                      buttonColor: Colors.black,
                      onPressed: () {
                        ref.read(loginFormProvider.notifier).onFormSubmit();
                      },
                    )),
              if (!isLoading)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿No tienes cuenta?'),
                    TextButton(
                        onPressed: () {
                          if (!isLoading) {
                            context.push('/register');
                          }
                        },
                        child: const Text('Crea una aquí')),
                  ],
                ),
              if (isLoading)
                const Column(
                  children: [
                    SizedBox(height: 40),
                    Center(
                      child: Column(
                        spacing: 10,
                        children: [
                          CircularProgressIndicator(strokeWidth: 3),
                          Text('Iniciando sesión...'),
                        ],
                      ),
                    ),
                    SizedBox(height: 40),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
