import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:unimate_app/providers/auth_provider.dart';
import 'package:unimate_app/screens/main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  //create form
  final _formKey = GlobalKey<FormState>();

  //form fields
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // dispose controllers when screen removed
  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();   // listen auth changes and rebuild screen

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder:(context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child:  Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Form ( // group input fields for form validation
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Create account!',
                          style: TextStyle(
                              fontSize: 42.0,
                              fontFamily: 'Lora',
                              fontWeight: FontWeight.bold
                          ),
                        ),

                        SizedBox(height: 20.0,),

                        TextFormField(
                          controller: nameController,
                          validator: (value) {   // validate name
                            if (value == null || value.trim().isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: 'Name',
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

                            if (value.length < 8) {
                              return 'Password must be at least 8 characters';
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

                        SizedBox(height: 20.0,),

                        TextFormField(
                          controller: confirmPasswordController,
                          validator: (value) { // validate confirm password field
                            if (value == null || value.isEmpty) {
                              return 'Confirm Password is required';
                            }

                            if (passwordController.text != value) {
                              return 'Confirm password does not match';
                            }
                            return null;
                          },
                          obscureText: true, //hide entered password
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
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
                                final authProvider = context.read<AuthProvider>();  // access auth provider to perform register

                                // pass form values and get results
                                final success = await authProvider.register(
                                  nameController.text.trim(),
                                  emailController.text.trim(),
                                  passwordController.text,
                                  confirmPasswordController.text,
                                );

                                if (!mounted) return; // check screen is still alive?

                                if (success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Register successful'),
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
                                        authProvider.errorMessage ?? 'Registration failed',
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
                              'Register',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                        //login page
                        const SizedBox(height: 20.0),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account?'),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: const Text('Login'),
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