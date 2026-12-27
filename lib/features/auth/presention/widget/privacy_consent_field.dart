import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// حقل موافقة على سياسة الخصوصية، يتكامل مع Form.validate().
/// غير محدد افتراضيًا، والرابط قابل للضغط.
class PrivacyConsentField extends FormField<bool> {
  PrivacyConsentField({
    super.key,
    required VoidCallback onOpenPolicy,
    ValueChanged<bool>? onChanged,
    String? Function(bool?)? validator,
  }) : super(
         initialValue: false,
         validator: validator ?? _defaultValidator,
         builder: (state) => _PrivacyConsentView(
           state: state,
           onOpenPolicy: onOpenPolicy,
           onChanged: onChanged,
         ),
       );

  static String? _defaultValidator(bool? v) =>
      v == true ? null : 'لازم توافق على سياسة الخصوصية عشان تكمل';
}

class _PrivacyConsentView extends StatefulWidget {
  const _PrivacyConsentView({
    required this.state,
    required this.onOpenPolicy,
    this.onChanged,
  });

  final FormFieldState<bool> state;
  final VoidCallback onOpenPolicy;
  final ValueChanged<bool>? onChanged;

  @override
  State<_PrivacyConsentView> createState() => _PrivacyConsentViewState();
}

class _PrivacyConsentViewState extends State<_PrivacyConsentView> {
  late final TapGestureRecognizer _policyTap;

  @override
  void initState() {
    super.initState();
    _policyTap = TapGestureRecognizer()..onTap = widget.onOpenPolicy;
  }

  @override
  void didUpdateWidget(covariant _PrivacyConsentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _policyTap.onTap = widget.onOpenPolicy;
  }

  @override
  void dispose() {
    _policyTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final checked = widget.state.value ?? false;
    final textColor = widget.state.hasError
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: checked,
              onChanged: (v) {
                final value = v ?? false;
                widget.state.didChange(value);
                widget.onChanged?.call(value);
              },
            ),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
                  children: [
                    const TextSpan(text: 'أوافق على '),
                    TextSpan(
                      text: 'سياسة الخصوصية',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                      recognizer: _policyTap,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (widget.state.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 4, right: 12),
            child: Text(
              widget.state.errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}
