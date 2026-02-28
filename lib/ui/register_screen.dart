import 'package:flutter/material.dart';
import 'package:future/ui/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final PageController _controller = PageController();
  int currentStep = 0;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool obscureConfirm = true;

  void nextStep() {
    if (currentStep == 0 && !_formKey1.currentState!.validate()) return;
    if (currentStep == 1 && !_formKey2.currentState!.validate()) return;

    if (currentStep < 2) {
      setState(() => currentStep++);
      _controller.animateToPage(
        currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
      _controller.animateToPage(
        currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }else{
      Navigator.pushReplacement(context,MaterialPageRoute(builder: (context) => LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SizedBox(
              height: constraints.maxHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: previousStep,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.arrow_back_ios,
                            size: 16,
                            color: Color(0xFF2E4A6B),
                          ),
                          Text(
                            "Sign In",
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF2E4A6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  /// Logo
                  Image.asset(
                    'assets/images/logo.png',
                    width: 80,
                    height: 80,
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    height: MediaQuery.sizeOf(context).height / 1.4,
                    child: PageView(
                      controller: _controller,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        stepOne(),
                        stepTwo(),
                        stepThree(),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget stepOne() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey1,
        child: Column(
          children: [
            const Text(
              "Sign Up",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2E4A6B),
              ),
            ),
            const SizedBox(height: 20),

            input("Employee ID"),
            input("Full name"),
            input("Phone number"),
            input("Email"),
            input("Country"),

            mainButton("Next", nextStep),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget stepTwo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey2,
        child: Column(
          children: [
            const Text(
              "Sign Up",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2E4A6B),
              ),
            ),
            const SizedBox(height: 20),

            passwordField("Password", true),
            passwordField("Confirm password", false),

            input("Air lines"),
            input("Plane type"),
            input("Job position"),

            mainButton("Send OTP", nextStep),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget stepThree() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 20),

          const Text("We just sent an SMS",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2E4A6B))),
          const SizedBox(height: 10),
          const Text("Enter the security code",style: TextStyle(fontSize: 16, color: Color(0xFF2E4A6B))),
          const SizedBox(height: 5),
          const Text("+966531234545",style: TextStyle(fontSize: 16, color: Color(0xFF2E4A6B))),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              4,
                  (index) => Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  border: Border.all(),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          mainButton("Verify", () {
            print("Verify pressed");
          }),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget input(String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget passwordField(String hint, bool isMain) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        obscureText: isMain ? obscurePassword : obscureConfirm,
        validator: (v) => v!.length < 6 ? "Min 6 chars" : null,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          suffixIcon: IconButton(
            icon: Icon(Icons.visibility_off),
            onPressed: () {
              setState(() {
                if (isMain) {
                  obscurePassword = !obscurePassword;
                } else {
                  obscureConfirm = !obscureConfirm;
                }
              });
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget mainButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E4A6B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Text(text, style: TextStyle(color: Colors.white)),
      ),
    );
  }
}