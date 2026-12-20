import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_radii.dart';
import '../theme/theme_ext.dart';

/// Labelled text field using the app's input theme.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.readOnly = false,
    this.onTap,
    this.errorText,
    this.inputFormatters,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;
  final bool readOnly;
  final VoidCallback? onTap;
  final String? errorText;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (label != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(label!, style: context.text.labelLarge),
          ),
        TextField(
          controller: controller,
          focusNode: focusNode,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          maxLines: maxLines,
          minLines: minLines,
          maxLength: maxLength,
          autofocus: autofocus,
          readOnly: readOnly,
          onTap: onTap,
          inputFormatters: inputFormatters,
          textCapitalization: textCapitalization,
          style: context.text.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            counterText: '',
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 22),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

/// Moroccan phone number input with a fixed +212 prefix. Digits are always
/// laid out left-to-right, even in Arabic.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onCountryChanged,
    this.countryCode = '+212',
    this.errorText,
    this.autofocus = false,
    this.hint = '6 12 34 56 78',
    this.maxLength = 9,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onCountryChanged;
  final String countryCode;
  final String? errorText;
  final bool autofocus;
  final String hint;
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    final bool hasError = errorText != null;
    final Color border =
        hasError ? context.scheme.error : context.scheme.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            children: <Widget>[
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.softFill,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: countryCode,
                    isDense: true,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    items: const <DropdownMenuItem<String>>[
                      DropdownMenuItem(value: '+212', child: Text('🇲🇦 +212')),
                      DropdownMenuItem(value: '+86', child: Text('🇨🇳 +86')),
                    ],
                    onChanged: onCountryChanged == null ? null : (String? value) {
                      if (value != null) onCountryChanged!(value);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: autofocus,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(maxLength),
                  ],
                  style: context.text.titleMedium?.copyWith(letterSpacing: 1),
                  decoration: InputDecoration(
                    hintText: hint,
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      borderSide: BorderSide(color: context.scheme.error),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      borderSide: BorderSide(color: border),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8, start: 4),
            child: Text(errorText!, style: context.text.bodySmall?.copyWith(color: context.scheme.error)),
          ),
      ],
    );
  }
}

/// One-time-code input: [length] boxes driven by a single hidden field.
class OtpField extends StatefulWidget {
  const OtpField({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.errorText,
    this.semanticLabel = 'Verification code',
  });

  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final String? errorText;
  final String semanticLabel;

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _focus.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onText() {
    final String text = _controller.text;
    widget.onChanged(text);
    if (text.length == widget.length) {
      widget.onCompleted?.call(text);
    }
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final String text = _controller.text;
    final bool hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          textField: true,
          label: widget.semanticLabel,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _focus.requestFocus(),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Stack(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      for (int i = 0; i < widget.length; i++)
                        _OtpBox(
                          char: i < text.length ? text[i] : '',
                          focused: _focus.hasFocus &&
                              (i == text.length ||
                                  (i == widget.length - 1 &&
                                      text.length == widget.length)),
                          error: hasError,
                        ),
                    ],
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: widget.length,
                        enableInteractiveSelection: false,
                        showCursor: false,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(counterText: ''),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 10, start: 4),
            child: Text(
              widget.errorText!,
              style: context.text.bodySmall?.copyWith(
                color: context.scheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.char,
    required this.focused,
    required this.error,
  });

  final String char;
  final bool focused;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final Color border = error
        ? context.scheme.error
        : focused
            ? context.scheme.primary
            : context.scheme.outline;
    return AnimatedContainer(
      duration: context.motion(const Duration(milliseconds: 150)),
      width: 48,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: char.isEmpty ? context.cardColor : context.orangeTint,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: border, width: focused ? 2 : 1.2),
      ),
      child: Text(char, style: context.text.headlineSmall),
    );
  }
}

/// Rounded search box. Pass [onTap] with [readOnly] to use it as a button
/// that opens the search page.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.trailing,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final Widget? trailing;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search_rounded, color: context.mutedColor),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: context.text.bodyLarge,
              decoration: InputDecoration.collapsed(
                hintText: hint,
                hintStyle: context.text.bodyLarge?.copyWith(
                  color: context.mutedColor,
                ),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
