
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final GlobalKey<FormState> _formkey =
      GlobalKey<FormState>();

  final TextEditingController _emailController =
      TextEditingController();

  final TextEditingController _passwordController =
      TextEditingController();

  bool _passwordVisible = false;
  bool _isLoading = false;

  // Connexion avec Supabase
  Future<void> loginUser() async {

    if (_isLoading) return;

    if (!_formkey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _isLoading = true;
    });

    try {

      final result =
          await Supabase.instance.client.auth
              .signInWithPassword(
        email: email,
        password: password,
      );

      if (!mounted) return;

      if (result.session != null) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Connexion réussie.'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
          (route) => false,
        );

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Impossible de se connecter.'),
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
          content: Text('Erreur de connexion : $e'),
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

  // Liberation des controllers
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor: Colors.purple,

        title: Text(
          "Login Page",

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

              Text(
                "Welcome back",

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Colors.purple,
                  fontWeight: FontWeight.w500,
                  fontSize: 30,
                ),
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

              SizedBox(height: 20),

              // Bouton Login
              ElevatedButton(

                onPressed:
                    _isLoading ? null : loginUser,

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
                        "login",

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),

              SizedBox(height: 20),

              // Navigation vers RegisterPage
              TextButton(

                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pushNamed(
                          context,
                          '/register',
                        );
                      },

                child: Text(
                  "Don't have an account? Sign up",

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
