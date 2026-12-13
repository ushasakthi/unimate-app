import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/providers/auth_provider.dart';
import 'package:unimate_app/screens/dashboard_screen.dart';
import 'package:unimate_app/screens/main_screen.dart';
import 'package:unimate_app/screens/register_screen.dart';

// Login screen with changing state
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  //create form
  final _formKey = GlobalKey<FormState>();

  //form fields
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // dispose controllers when screen removed
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();   // listen auth changes and rebuild screen

    //
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder:(context, constraints) {
            return SingleChildScrollView( //scroller view added
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Form ( // group input fields for form validation
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Welcome!',
                          style: TextStyle(
                              fontSize: 42.0,
                              fontFamily: 'Lora',
                              fontWeight: FontWeight.bold
                          ),
                        ),

                        SizedBox(height: 20.0,),

                        TextFormField(
                          controller: emailController,
                          validator: (value) {   // validate email address
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim())) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Email',
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                    color: Theme.of(context).colorScheme.primary)),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            errorBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.red),
                            ),
                          ),
                        ),

                        SizedBox(height: 20.0,),

                        TextFormField(
                          controller: passwordController,
                          validator: (value) { // validate password field
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            return null;
                          },
                          obscureText: true, //hide entered password
                          decoration: InputDecoration(
                            labelText: 'Password',
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: Theme.of(context).colorScheme.primary,
                                )),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            errorBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.red),
                            ),
                            focusedErrorBorder: const OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.red),
                            ),
                          ),
                        ),

                        SizedBox(height: 40.0,),


                        SizedBox(
                          height: 60.0,
                          width: MediaQuery.of(context).size.width,
                          child: ElevatedButton(
                            onPressed: auth.isLoading ? null : () async { // disable button when processing
                              if (_formKey.currentState!.validate()) { // validate all fields before calling api
                                final authProvider = context.read<AuthProvider>();  // access auth provider to perform login

                                // pass form values and get results
                                final success = await authProvider.login(
                                  emailController.text.trim(),
                                  passwordController.text,
                                );

                                if (!mounted) return; // check screen is still alive?

                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Login successful'),
                                    ),
                                  );
                                  Navigator.pushReplacement( //replace the current screen
                                      context, MaterialPageRoute(
                                      builder: (context) => MainScreen()),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        authProvider.errorMessage ?? 'Login failed',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              shape: BeveledRectangleBorder(
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            child: auth.isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text(
                              'Login',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                        //register link
                        const SizedBox(height: 20.0),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don't have an account?"),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text('Create account'),
                            ),
                          ],
                        ),

                      ],
                    ),),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}