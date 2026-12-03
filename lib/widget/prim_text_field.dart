import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PrimTextField extends StatefulWidget {
  const PrimTextField({
    super.key,
    required this.controller,
    required this.field,
    required this.hintText,
    required this.icon,
    required this.inputType,
    this.isObscureText = false,
    this.isRequired = true,
    this.customErrorMessage,
    this.validator,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String field;
  final String hintText;
  final IconData icon;
  final TextInputType inputType;
  final bool isObscureText;
  final bool isRequired;
  final String? customErrorMessage;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<PrimTextField> createState() => _PrimTextFieldState();
}

class _PrimTextFieldState extends State<PrimTextField> {
  late bool _obscured = widget.isObscureText;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            widget.field,
            style: tt.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscured,
          inputFormatters: widget.inputFormatters,
          keyboardType: widget.inputType,
          decoration: InputDecoration(
            hintText: widget.hintText,
            prefixIcon: Icon(widget.icon),
            suffixIcon: widget.isObscureText
                ? IconButton(
                    icon: Icon(
                      _obscured
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : null,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return widget.isRequired
                  ? (widget.customErrorMessage ??
                      'Sila Masukkan ${widget.field} Anda')
                  : null;
            }
            return widget.validator?.call(value);
          },
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}
