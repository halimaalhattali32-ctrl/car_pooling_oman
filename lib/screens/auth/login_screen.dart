import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? emailError;
  String? passwordError;

  bool isLoading = false;
  bool isPasswordVisible = false;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    autoLogin();
    loadRememberedEmail();
  }

  // ================= AUTO LOGIN =================
  Future<void> autoLogin() async {
    final session = Supabase
        .instance.client.auth.currentSession;

    if (session != null) {
      Future.delayed(Duration.zero, () {
        Navigator.pushReplacementNamed(
            context, '/home');
      });
    }
  }

  // ================= LOAD REMEMBERED EMAIL =================
  Future<void> loadRememberedEmail() async {
    final prefs =
        await SharedPreferences.getInstance();

    final savedEmail =
        prefs.getString('saved_email');

    if (savedEmail != null) {
      setState(() {
        emailController.text = savedEmail;
        rememberMe = true;
      });
    }
  }

  // ================= LOGIN =================
  Future<void> login() async {
    if (isLoading) return;

    setState(() {
      emailError = null;
      passwordError = null;
      isLoading = true;
    });

    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || !email.contains("@")) {
      emailError = "Enter valid email";
    }

    if (password.isEmpty) {
      passwordError = "Enter password";
    }

    setState(() {});

    if (emailError != null ||
        passwordError != null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    try {
      FocusScope.of(context).unfocus();

      final res = await Supabase
          .instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // ================= REMEMBER ME =================
      final prefs =
          await SharedPreferences.getInstance();

      if (rememberMe) {
        await prefs.setString(
            'saved_email', email);
      } else {
        await prefs.remove('saved_email');
      }

      if (res.user != null) {
        if (!mounted) return;

        Navigator.pushReplacementNamed(
            context, '/home');
      }

    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // ================= MODERN GRADIENT BACKGROUND =================
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0B7A4B),
              Colors.black,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.all(20),

              child: Container(
                padding:
                    const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    20,
                  ),
                ),

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  children: [

                    const Text(
                      "Welcome Back 👋",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ================= EMAIL =================
                    TextField(
                      controller:
                          emailController,
                      decoration:
                          InputDecoration(
                        labelText: "Email",
                        prefixIcon:
                            const Icon(
                          Icons.email,
                        ),
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            15,
                          ),
                        ),
                      ),
                    ),

                    if (emailError != null)
                      errorText(emailError!),

                    const SizedBox(height: 15),

                    // ================= PASSWORD =================
                    TextField(
                      controller:
                          passwordController,
                      obscureText:
                          !isPasswordVisible,
                      decoration:
                          InputDecoration(
                        labelText:
                            "Password",
                        prefixIcon:
                            const Icon(
                          Icons.lock,
                        ),

                        suffixIcon: IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons
                                    .visibility
                                : Icons
                                    .visibility_off,
                          ),
                          onPressed: () {
                            setState(() {
                              isPasswordVisible =
                                  !isPasswordVisible;
                            });
                          },
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            15,
                          ),
                        ),
                      ),
                    ),

                    if (passwordError != null)
                      errorText(passwordError!),

                    const SizedBox(height: 10),

                    // ================= REMEMBER ME =================
                    Row(
                      children: [

                        Checkbox(
                          value: rememberMe,
                          onChanged:
                              (value) {
                            setState(() {
                              rememberMe =
                                  value!;
                            });
                          },
                        ),

                        const Text(
                            "Remember me"),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // ================= LOGIN BUTTON =================
                    SizedBox(
                      width:
                          double.infinity,
                      height: 50,

                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              const Color(
                                  0xFF0B7A4B),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                              15,
                            ),
                          ),
                        ),

                        onPressed:
                            isLoading
                                ? null
                                : login,

                        child: isLoading
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white,
                              )
                            : const Text(
                                "Login",
                                style:
                                    TextStyle(
                                  fontSize:
                                      18,
                                  color:
                                      Colors.white,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: () {
                        Navigator
                            .pushNamed(
                          context,
                          '/signup',
                        );
                      },
                      child: const Text(
                        "Don't have an account? Sign up",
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
  }

  Widget errorText(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 10,
        top: 5,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.red,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}