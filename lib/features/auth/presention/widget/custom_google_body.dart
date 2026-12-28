import 'package:elbalad_app/core/widget/custom_snakbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:elbalad_app/core/app/model/service_provider_model.dart';
import 'package:elbalad_app/core/app/model/user_model.dart';
import 'package:elbalad_app/core/router/app_routes.dart';
import 'package:elbalad_app/core/app/theme/app_colors.dart';
import 'package:elbalad_app/core/app/theme/app_style.dart';
import 'package:elbalad_app/core/app/utils/app_validate.dart';
import 'package:elbalad_app/core/app/constant/assets/app_image.dart';
import 'package:elbalad_app/core/app/constant/data/app_list.dart';
import 'package:elbalad_app/core/app/constant/data/app_constantat.dart';
import 'package:elbalad_app/core/widget/custom_text_form.dart';
import 'package:elbalad_app/core/widget/cutom_button.dart';
import 'package:elbalad_app/features/auth/presention/cubits/google_cubit/google_cubit.dart';
import 'package:elbalad_app/features/auth/presention/widget/custom_service_provider_body.dart';
import 'package:elbalad_app/features/auth/presention/widget/custom_togle_user_or_provider_button_widget.dart';
import 'package:elbalad_app/features/auth/presention/widget/privacy_consent_field.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomGoogleBody extends StatefulWidget {
  const CustomGoogleBody({super.key, required this.isLoading});

  final bool isLoading;

  @override
  State<CustomGoogleBody> createState() => _CustomGoogleBodyState();
}

class _CustomGoogleBodyState extends State<CustomGoogleBody> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isServiceProvider = true;
  Sector selectedSector = Sector.elBald;
  String? selectCategory;
  AutovalidateMode vali = AutovalidateMode.disabled;
  bool _accepted = false; // ← جديد

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.isLoading;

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
              selectedRole: isServiceProvider,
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
            text: 'المتابعة بجوجل',
            color: AppColors.secondaryColor,
            buttonIcon: Image.asset(AppImage.google),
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
        id: '',
        name: nameController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        jobTitle: selectCategory != null ? [selectCategory!] : null,
        sector: selectedSector,
      );
      await context.read<GoogleCubit>().signUpServiceProvider(
        provider: provider,
      );
    } else {
      final user = UserModel(
        id: '',
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
      );
      await context.read<GoogleCubit>().signUpUser(user: user);
    }
  }
}
