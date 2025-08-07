// lib/features/profile/screens/profile_screen.dart
import 'package:flutter/material.dart';

// Temanızdaki renkleri buradan import ettiğinizi varsayıyorum
// Örneğin: import 'package:advisor_app/constants.dart';
// Şu an için kBlackColor gibi değişkenler tanımlanmamış olabilir,
// bu yüzden ben direkt renk kodlarını kullanacağım.
const kBlackColor = Color(0xFF393939);
const kLightBlackColor = Color(0xFF8F8F8F);
const kIconColor = Color(0xFFF48A37);
const kProgressIndicator = Color(0xFFBE7066);

final kShadowColor = const Color(0xFFD3D3D3).withOpacity(.84);


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  final _formKey = GlobalKey<FormState>(); // Form doğrulama için

  bool _isObscureCurrentPassword = true;
  bool _isObscureNewPassword = true;
  bool _isObscureConfirmNewPassword = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  void _updatePassword() {
    if (_formKey.currentState!.validate()) {
      // Form geçerliyse
      String currentPassword = _currentPasswordController.text;
      String newPassword = _newPasswordController.text;
      String confirmNewPassword = _confirmNewPasswordController.text;

      if (newPassword != confirmNewPassword) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yeni şifreler eşleşmiyor!')),
        );
        return;
      }

      // Burada parola güncelleme işlemini yapacaksınız.
      // Genellikle bir AuthService veya UserService ile backend'e istek gönderilir.
      debugPrint('Mevcut Şifre: $currentPassword');
      debugPrint('Yeni Şifre: $newPassword');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şifre güncelleme işlemi başlatıldı...')),
      );

      // Başarılı veya başarısız duruma göre kullanıcıya bildirim gösterin
      // Örneğin:
      // if (await _authService.updatePassword(currentPassword, newPassword)) {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(content: Text('Şifreniz başarıyla güncellendi!')),
      //   );
      //   Navigator.pop(context); // Önceki sayfaya dön
      // } else {
      //   ScaffoldMessenger.of(context).showSnackBar(
      //     const SnackBar(content: Text('Şifre güncellenirken bir hata oluştu.')),
      //   );
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.purple.shade50, // MovieHomeScreen ile aynı arka plan
      appBar: AppBar(
        title: const Text('Parolayı Güncelle', style: TextStyle(color: kBlackColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: kBlackColor),
          onPressed: () {
            Navigator.pop(context); // Geri dönme butonu
          },
        ),
      ),
      body: Stack(
        children: [
          Positioned(
            top: screenHeight * 0.05, // Başlık ve form için biraz yukarıdan başla
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(50),
                  topRight: Radius.circular(50),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 30.0, 20.0, 20.0),
                child: SingleChildScrollView( // Form uzun olursa kaydırılabilir olsun
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          'Parolanızı Güncelleyin',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: kBlackColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),

                        // Mevcut Şifre
                        TextFormField(
                          controller: _currentPasswordController,
                          obscureText: _isObscureCurrentPassword,
                          decoration: InputDecoration(
                            labelText: 'Mevcut Şifre',
                            hintText: 'Mevcut şifrenizi girin',
                            prefixIcon: const Icon(Icons.lock_outline, color: kLightBlackColor),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isObscureCurrentPassword ? Icons.visibility_off : Icons.visibility,
                                color: kLightBlackColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isObscureCurrentPassword = !_isObscureCurrentPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                            contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Mevcut şifrenizi giriniz.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Yeni Şifre
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: _isObscureNewPassword,
                          decoration: InputDecoration(
                            labelText: 'Yeni Şifre',
                            hintText: 'Yeni şifrenizi girin',
                            prefixIcon: const Icon(Icons.lock_reset, color: kLightBlackColor),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isObscureNewPassword ? Icons.visibility_off : Icons.visibility,
                                color: kLightBlackColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isObscureNewPassword = !_isObscureNewPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                            contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Yeni şifrenizi giriniz.';
                            }
                            if (value.length < 6) {
                              return 'Şifre en az 6 karakter olmalıdır.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Yeni Şifre Tekrar
                        TextFormField(
                          controller: _confirmNewPasswordController,
                          obscureText: _isObscureConfirmNewPassword,
                          decoration: InputDecoration(
                            labelText: 'Yeni Şifre Tekrar',
                            hintText: 'Yeni şifrenizi tekrar girin',
                            prefixIcon: const Icon(Icons.lock_reset, color: kLightBlackColor),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isObscureConfirmNewPassword ? Icons.visibility_off : Icons.visibility,
                                color: kLightBlackColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isObscureConfirmNewPassword = !_isObscureConfirmNewPassword;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.grey[200],
                            contentPadding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 15.0),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Yeni şifrenizi tekrar giriniz.';
                            }
                            if (value != _newPasswordController.text) {
                              return 'Şifreler eşleşmiyor!';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 30),

                        ElevatedButton(
                          onPressed: _updatePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kIconColor, // MovieHomeScreen'deki buton rengi
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          child: const Text(
                            'Parolayı Güncelle',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      // MovieHomeScreen'deki gibi alt gezinme çubuğu veya FAB butonu burada olmayabilir,
      // çünkü bu bir form sayfası. Eğer yine de olmasını isterseniz ekleyebilirsiniz.
      // bottomNavigationBar: ...
      // floatingActionButtonLocation: ...
      // floatingActionButton: ...
    );
  }
}