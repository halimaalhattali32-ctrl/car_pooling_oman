import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() =>
      _SignupScreenState();
}

class _SignupScreenState
    extends State<SignupScreen> {

  final emailController =
      TextEditingController();

  final passwordController =
      TextEditingController();

  String? emailError;
  String? passwordError;

  bool isLoading = false;
  bool isPasswordVisible = false;
  bool saveEmail = true;

  @override
  void initState() {
    super.initState();
    loadSavedEmail();
  }

  // ================= LOAD SAVED EMAIL =================
  Future<void> loadSavedEmail() async {
    final prefs =
        await SharedPreferences.getInstance();

    final savedEmail =
        prefs.getString('saved_email');

    if (savedEmail != null) {
      emailController.text = savedEmail;
    }
  }

  // ================= SIGN UP =================
  Future<void> signup() async {

    if (isLoading) return;

    setState(() {
      emailError = null;
      passwordError = null;
      isLoading = true;
    });

    final email =
        emailController.text.trim();

    final password =
        passwordController.text.trim();

    // ================= VALIDATION =================

    if (email.isEmpty) {
      emailError = "Email is required";

    } else if (!email.contains("@")) {
      emailError =
          "Email must contain @";
    }

    if (password.isEmpty) {
      passwordError =
          "Password is required";

    } else if (password.length < 8) {
      passwordError =
          "Password must be at least 8 characters";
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

      // ================= CREATE USER =================
      await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );
      // ================= SAVE EMAIL =================
      final prefs =
          await SharedPreferences.getInstance();

      if (saveEmail) {
        await prefs.setString(
          'saved_email',
          email,
        );
      } else {
        await prefs.remove('saved_email');
      }

      if (!mounted) return;

      // ================= SUCCESS =================
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Account created successfully 🎉"),
          backgroundColor:
              Colors.green,
        ),
      );

      Navigator.pushReplacementNamed(
        context,
        '/home',
      );

    } on AuthException catch (e) {

      String message = e.message;

      // ================= FRIENDLY ERRORS =================
      if (message.contains(
          "rate limit")) {

        message =
            "Too many attempts. Please wait 30 seconds.";

      } else if (message.contains(
          "User already registered")) {

        message =
            "This email already has an account.";
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
              Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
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
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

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
                    25,
                  ),
                ),

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [

                    const Icon(
                      Icons.person_add,
                      size: 70,
                      color: Color(0xFF0B7A4B),
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Join Car Pooling Oman 🚗",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ================= EMAIL =================
                    TextField(
                      controller:
                          emailController,

                      keyboardType:
                          TextInputType.emailAddress,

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

                    const SizedBox(height: 20),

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

                        suffixIcon:
                            IconButton(
                          icon: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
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

                    // ================= SAVE EMAIL =================
                    Row(
                      children: [

                        Checkbox(
                          value: saveEmail,

                          onChanged: (value) {
                            setState(() {
                              saveEmail =
                                  value!;
                            });
                          },
                        ),

                        const Text(
                          "Remember email",
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // ================= SIGNUP BUTTON =================
                    SizedBox(
                      width:
                          double.infinity,

                      height: 55,

                      child:
                          ElevatedButton(
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              const Color(
                            0xFF0B7A4B,
                          ),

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
                                : signup,

                        child: isLoading
                            ? const CircularProgressIndicator(
                                color:
                                    Colors.white,
                              )
                            : const Text(
                                "Sign Up",
                                style:
                                    TextStyle(
                                  fontSize:
                                      18,
                                  color:
                                      Colors.white,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // ================= LOGIN =================
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/login',
                        );
                      },

                      child: const Text(
                        "Already have an account? Login",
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

  // ================= ERROR TEXT =================
  Widget errorText(String text) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 5,
        left: 5,
      ),

      child: Align(
        alignment:
            Alignment.centerLeft,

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