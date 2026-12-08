
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  final TextEditingController _passwordConfController =
      TextEditingController();

  final _formkey = GlobalKey<FormState>();

  bool _passwordVisible = false;
  bool _isLoading = false;

  // Inscription avec Supabase
  Future<void> registerUser() async {

    if (_isLoading) return;

    if (!_formkey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
    });

    try {

      final result =
          await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (result.session != null) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inscription réussie !'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
          (route) => false,
        );

      } else if (result.user != null) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Vérifiez votre email pour confirmer votre compte.',
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inscription impossible.'),
            backgroundColor: Colors.red,
          ),
        );

      }

    } on AuthException catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur d’inscription : $e'),
          backgroundColor: Colors.red,
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

    }
  }

  // Validation de l'email
  String? _validateEmail(String? value) {

    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }

    final emailPattern =
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$';

    final regexp = RegExp(emailPattern);

    if (!regexp.hasMatch(value.trim())) {
      return 'Enter a valid email';
    }

    return null;
  }

  // Validation du mot de passe
  String? _validatePassword(String? value) {

    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }

    if (value.length < 6) {
      return 'Password must contain at least 6 characters';
    }

    return null;
  }

  // Confirmation du mot de passe
  String? _confirmePasswordValidator(String? value) {

    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value != _passwordController.text) {
      return 'Passwords do not match!';
    }

    return null;
  }

  // Liberation des controllers
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.purple,

        title: Text(
          "Register page",

          style: TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(

        padding: EdgeInsets.symmetric(
          horizontal: 20.0,
        ),

        child: Form(

          key: _formkey,

          child: Column(

            mainAxisAlignment:
                MainAxisAlignment.center,

            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [

              Image.asset(
                "images/icon2.jpeg",
                width: 80,
                height: 80,
              ),

              SizedBox(height: 30),

              // Email
              TextFormField(

                controller: _emailController,

                keyboardType:
                    TextInputType.emailAddress,

                decoration: InputDecoration(

                  labelText: "Email",

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),

                  prefixIcon: Icon(Icons.email),
                ),

                validator: _validateEmail,
              ),

              SizedBox(height: 30),

              // Password
              TextFormField(

                obscureText: !_passwordVisible,

                controller: _passwordController,

                decoration: InputDecoration(

                  labelText: "Password",

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),

                  prefixIcon: Icon(Icons.password),

                  suffixIcon: IconButton(

                    onPressed: () {
                      setState(() {
                        _passwordVisible =
                            !_passwordVisible;
                      });
                    },

                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),

                validator: _validatePassword,
              ),

              SizedBox(height: 30),

              // Confirmation du password
              TextFormField(

                obscureText: !_passwordVisible,

                controller: _passwordConfController,

                decoration: InputDecoration(

                  labelText: "Confirm Password",

                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),

                  prefixIcon: Icon(Icons.password),

                  suffixIcon: IconButton(

                    onPressed: () {
                      setState(() {
                        _passwordVisible =
                            !_passwordVisible;
                      });
                    },

                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),

                validator: _confirmePasswordValidator,
              ),

              SizedBox(height: 20),

              // Bouton Register
              ElevatedButton(

                onPressed:
                    _isLoading ? null : registerUser,

                style: ElevatedButton.styleFrom(

                  backgroundColor: Colors.indigo,

                  padding: EdgeInsets.symmetric(
                    vertical: 20,
                  ),

                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                ),

                child: _isLoading

                    ? SizedBox(
                        width: 25,
                        height: 25,

                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      )

                    : Text(
                        "register",

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              SizedBox(height: 20),

              // Navigation vers LoginPage
              TextButton(

                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },

                child: Text(
                  "If you already have an account. Login",

                  style: TextStyle(
                    color: Colors.purple,
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
