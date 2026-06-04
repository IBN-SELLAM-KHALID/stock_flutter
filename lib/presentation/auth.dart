import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stock_flutter/providers/user_provider.dart';
import 'package:stock_flutter/presentation/main_screen.dart';

class Auth extends StatefulWidget {
  const Auth({super.key});

  @override
  State<Auth> createState() => _AuthState();
}

class _AuthState extends State<Auth> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Stock Flutter - ESISA'),
      ),
      body: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  Icons.inventory_2_rounded,
                  size: MediaQuery.of(context).size.width * 0.15,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Gestion de Stock',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      hintText: 'Email',
                      label: Text(
                        'Email',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      suffix: Icon(Icons.email_rounded, color: Colors.grey),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _password,
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                      hintText: 'Mot de passe',
                      label: Text(
                        'Mot de passe',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      suffix: Icon(Icons.lock_rounded, color: Colors.grey),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.92,
                  child: ElevatedButton(
                    onPressed: userProvider.isLoading
                        ? null
                        : () async {
                            if (_email.text.isNotEmpty &&
                                _password.text.isNotEmpty) {
                              await context
                                  .read<UserProvider>()
                                  .login(_email.text.trim(), _password.text);

                              if (context.mounted &&
                                  context.read<UserProvider>().isAuthenticated) {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (_) => const MainScreen(),
                                  ),
                                );
                              }
                            }
                          },
                    child: userProvider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'Connexion',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    userProvider.message,
                    style: TextStyle(
                      color: userProvider.isAuthenticated
                          ? Colors.green
                          : Theme.of(context).colorScheme.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
