import 'package:flutter/material.dart';
import 'package:shoglana/core/theme/app_theme.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';

class ValidationInputField extends StatefulWidget {
  final String label;
  final String? hintText;
  final String? errorText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final bool showErrorMessage;
  final String? validationMessage;
  final int? maxLength;
  final int? minLength;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;

  const ValidationInputField({
    Key? key,
    required this.label,
    this.hintText,
    this.errorText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.inputFormatters,
    this.showErrorMessage = true,
    this.validationMessage,
    this.maxLength,
    this.minLength,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  }) : super(key: key);

  @override
  State<ValidationInputField> createState() => _ValidationInputFieldState();
}

class _ValidationInputFieldState extends State<ValidationInputField> {
  String? _errorMessage;
  bool _isValid = true;
  bool _isFocused = false;
  bool _isDirty = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (!_focusNode.hasFocus && !_isDirty) {
        _isDirty = true;
        if (widget.validator != null) {
          _errorMessage = widget.validator!(widget.controller.text);
          _isValid = _errorMessage == null;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 50.0,
            maxHeight: 120.0,
          ),
          child: TextFormField(
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            obscureText: widget.obscureText,
            maxLength: widget.maxLength,
            maxLines: widget.maxLines,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            focusNode: _focusNode,
            inputFormatters: widget.inputFormatters,
            decoration: InputDecoration(
              hintText: widget.hintText,
              prefixIcon: widget.prefixIcon,
              suffixIcon: widget.suffixIcon,
              errorText: _isDirty && !_isValid ? _errorMessage : null,
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _getBorderColor(),
                  width: 1.0,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _getBorderColor(),
                  width: 1.0,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: _isFocused ? AppTheme.primaryColor : _getBorderColor(),
                  width: _isFocused ? 2.0 : 1.0,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppTheme.errorColor,
                  width: 1.0,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: AppTheme.errorColor,
                  width: 2.0,
                ),
              ),
              errorStyle: TextStyle(
                color: AppTheme.errorColor,
                fontSize: 12,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              isDense: true,
              isCollapsed: false,
              filled: true,
              fillColor: AppTheme.backgroundColor,
            ),
            onChanged: (value) {
              setState(() {
                _isDirty = true;
                if (widget.validator != null) {
                  _errorMessage = widget.validator!(value);
                  _isValid = _errorMessage == null;
                }
              });
            },
            validator: (value) {
              if (widget.validator != null) {
                setState(() {
                  _errorMessage = widget.validator!(value);
                  _isValid = _errorMessage == null;
                });
              }
              return _errorMessage;
            },
          ),
        ),
        if (widget.validationMessage != null && _isDirty && _isValid)
          Padding(
            padding: const EdgeInsets.only(top: 4.0, right: 8.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle,
                  color: AppTheme.successColor,
                  size: 14,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    widget.validationMessage!,
                    style: TextStyle(
                      color: AppTheme.successColor,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Color _getBorderColor() {
    if (_isDirty) {
      if (!_isValid) {
        return AppTheme.errorColor;
      } else if (_isValid) {
        return AppTheme.successColor;
      }
    }
    return Colors.grey.shade300;
  }
} 