import 'package:flutter/material.dart';
import 'package:advisor_app/consttants.dart';
import 'package:advisor_app/widgets/two_sides_rounded_button.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:http/io_client.dart';
import 'dart:io';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        var ioClient = HttpClient();
        ioClient.badCertificateCallback = (X509Certificate cert, String host, int port) => true; // Sertifikayı geç
        var client = IOClient(ioClient);

        final response = await client.post(
          Uri.parse('https://172.20.10.2:8002/register/'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': _nameController.text.trim(),
            'surname': _surnameController.text.trim(),
            'email': _emailController.text.trim(),
            'password': _passwordController.text.trim(),
          }),
        );

        setState(() => _isLoading = false);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Kayıt başarılı, ID: ${data['user_id']}')),
          );
          Navigator.pushReplacementNamed(context, '/welcome');
        } else {
          final errorMessage = 'Kayıt başarısız: Status ${response.statusCode}, Body: ${response.body}';
          print(errorMessage); // Log error to console
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        final errorMessage = 'Bağlantı hatası: $e';
        print(errorMessage); // Log error to console
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/main_page_bg.png"),
              alignment: Alignment.topCenter,
              fit: BoxFit.fitWidth,
            ),
            color: kShadowColor.withOpacity(0.1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(height: size.height * 0.15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Kayıt Ol!",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: kBlackColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Text(
                "Lütfen bilgilerinizi girin",
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: kLightBlackColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 50),
              Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: "Ad",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(29.0),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.person, color: kIconColor),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Ad gereklidir' : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: TextFormField(
                        controller: _surnameController,
                        decoration: InputDecoration(
                          hintText: "Soyad",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(29.0),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.person_outline, color: kIconColor),
                        ),
                        validator: (value) => value == null || value.isEmpty ? 'Soyad gereklidir' : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: "E-posta",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(29.0),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.email, color: kIconColor),
                        ),
                        validator: (value) => (value == null || value.isEmpty || !value.contains('@')) ? 'Geçerli bir e-posta girin' : null,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      child: TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: "Şifre",
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(29.0),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.lock, color: kIconColor),
                        ),
                        validator: (value) => value == null || value.isEmpty || value.length < 6 ? 'Şifre en az 6 karakter olmalı' : null,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30),
              _isLoading
                  ? CircularProgressIndicator(color: kProgressIndicator)
                  : TwoSideRoundedButton(
                text: "Kayıt Ol",
                radius: 29,
                press: _register,
              ),
              SizedBox(height: size.height * 0.15),
            ],
          ),
        ),
      ),
    );
  }
}