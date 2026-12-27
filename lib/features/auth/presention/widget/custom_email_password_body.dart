import 'package:elbalad_app/core/app/constant/data/app_constantat.dart';
import 'package:elbalad_app/core/widget/custom_snakbar_widget.dart';
import 'package:elbalad_app/features/auth/presention/widget/privacy_consent_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:elbalad_app/core/app/model/service_provider_model.dart';
import 'package:elbalad_app/core/app/model/user_model.dart';
import 'package:elbalad_app/core/router/app_routes.dart';
import 'package:elbalad_app/core/app/theme/app_colors.dart';
import 'package:elbalad_app/core/app/theme/app_style.dart';
import 'package:elbalad_app/core/app/utils/app_validate.dart';
import 'package:elbalad_app/core/app/constant/data/app_list.dart';
import 'package:elbalad_app/core/widget/custom_text_form.dart';
import 'package:elbalad_app/core/widget/cutom_button.dart';
import 'package:elbalad_app/features/auth/presention/cubits/email_password_cubit/email_and_password_cubit.dart';
import 'package:elbalad_app/features/auth/presention/widget/custom_service_provider_body.dart';
import 'package:elbalad_app/features/auth/presention/widget/custom_togle_user_or_provider_button_widget.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomEmailPasswordBody extends StatefulWidget {
  const CustomEmailPasswordBody({super.key, required this.isLoading});

  final bool isLoading;

  @override
  State<CustomEmailPasswordBody> createState() =>
      _CustomEmailPasswordBodyState();
}

class _CustomEmailPasswordBodyState extends State<CustomEmailPasswordBody> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final formKey = GlobalKey<FormState>();

  bool isServiceProvider = true;
  Sector selectedSector = Sector.elBald;
  String? selectCategory;
  bool obscureText = true;
  bool _accepted = false; // ← جديد
  AutovalidateMode vali = AutovalidateMode.disabled;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.isLoading; // ← مصدر واحد للحقيقة

    return Form(
      key: formKey,
      autovalidateMode: vali,
      child: Column(
        children: [
          CustomTextForm(
            pIcon: Icons.person_2_outlined,
            text: 'الاسم بالكامل',
            textController: nameController,
            kType: TextInputType.name,
            enabled: !loading,
            validator: (val) => AppValidate.name(val),
          ),
          const SizedBox(height: 10),
          CustomTextForm(
            pIcon: Icons.phone_android,
            text: 'رقم الهاتف',
            textController: phoneController,
            kType: TextInputType.phone,
            enabled: !loading,
            validator: (val) => AppValidate.phone(val),
          ),
          const SizedBox(height: 12),
          AbsorbPointer(
            absorbing: loading,
            child: CustomTogleUserOrProviderButtonWidget(
              selectedRole: true,
              onChanged: (isProvider) {
                setState(() => isServiceProvider = isProvider);
              },
            ),
          ),
          const SizedBox(height: 12),
          if (isServiceProvider)
            CustomServiceProviderBody(
              selectedSector: selectedSector,
              onSectorChanged: (val) {
                setState(() {
                  selectedSector = val;
                  selectCategory = null;
                });
              },
              onCategoryChanged: (categ) {
                selectCategory = categ;
              },
            ),
          const SizedBox(height: 12),
          CustomTextForm(
            pIcon: Icons.email_outlined,
            text: 'ادخل البريد الالكتروني',
            textController: emailController,
            kType: TextInputType.emailAddress,
            enabled: !loading,
            validator: (val) => AppValidate.email(val),
          ),
          const SizedBox(height: 12),
          CustomTextForm(
            text: 'ادخل الباسورد',
            textController: passwordController,
            kType: TextInputType.text,
            enabled: !loading,
            obscureText: obscureText,
            validator: (val) => AppValidate.password(val),
            pIcon: Icons.lock,
            sIcon: IconButton(
              tooltip: obscureText ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
              onPressed: () => setState(() => obscureText = !obscureText),
              icon: Icon(obscureText ? Icons.visibility : Icons.visibility_off),
            ),
          ),
          const SizedBox(height: 12),
          PrivacyConsentField(
            onOpenPolicy: _openPrivacyPolicy,
            onChanged: (v) => setState(() => _accepted = v),
          ),
          const SizedBox(height: 20),
          CustomButton(
            onPressed: (!_accepted)
                ? () => CustomSnackBarWidget.showToast(
                    type: SnackBarType.warning,
                    message: 'لازم توافق على سياسة الخصوصية ',
                  )
                : !loading
                ? _submit
                : null,
            isLoading: loading,
            text: loading ? 'جاري انشاء الحساب' : 'ْانشاء الحساب',
            color: AppColors.secondaryColor,
            textStyle: AppStyles.text16BoldWhite,
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('هل لديك حساب؟', style: AppStyles.text20Regular),
              TextButton(
                onPressed: () => context.push(AppRoutes.signIn),
                child: Text('تسجيل الدخول', style: AppStyles.text20BoldGold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openPrivacyPolicy() async {
    try {
      final ok = await launchUrl(
        Uri.parse(AppConstantat.appPrivcyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && mounted) {
        _showSnack('مش قادر يفتح سياسة الخصوصية');
      }
    } catch (_) {
      if (mounted) _showSnack('حصل خطأ، حاول تاني');
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) {
      setState(() => vali = AutovalidateMode.always);
      return;
    }

    FocusScope.of(context).unfocus();

    if (isServiceProvider) {
      final provider = ServiceProviderModel(
        sector: selectedSector,
        id: '',
        name: nameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        jobTitle: selectCategory != null ? [selectCategory!] : null,
        role: AccountType.provider,
      );
      await context.read<EmailAndPasswordCubit>().signUpServiceProvider(
        provider: provider,
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    } else {
      final user = UserModel(
        id: '',
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        email: emailController.text.trim(),
      );
      await context.read<EmailAndPasswordCubit>().signUpUser(
        user: user,
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }
}
