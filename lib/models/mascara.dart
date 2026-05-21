import 'package:flutter/services.dart';

class MascaraTelefoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Remove qualquer caractere que não seja número
    final textoApenasNumeros = newValue.text.replaceAll(RegExp(r'\D'), '');
    final qtdNumeros = textoApenasNumeros.length;

    // Limita o máximo em 11 dígitos: (XX) XXXXX-XXXX
    if (qtdNumeros > 11) {
      return oldValue;
    }

    final buffer = StringBuffer();

    // Monta a máscara dinamicamente de acordo com o que é digitado
    for (int i = 0; i < qtdNumeros; i++) {
      if (i == 0) buffer.write('(');
      if (i == 2) buffer.write(') ');

      // Se tiver 11 dígitos é celular: (XX) XXXXX-XXXX
      // Se tiver 10 dígitos (ou menos enquanto digita) é fixo: (XX) XXXX-XXXX
      if (qtdNumeros == 11) {
        if (i == 7) buffer.write('-');
      } else {
        if (i == 6) buffer.write('-');
      }

      buffer.write(textoApenasNumeros[i]);
    }

    final stringMascarada = buffer.toString();

    return TextEditingValue(
      text: stringMascarada,
      selection: TextSelection.collapsed(offset: stringMascarada.length),
    );
  }
}
