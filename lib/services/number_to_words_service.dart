class NumberToWordsService {
  // ============================================================
  // ENGLISH
  // ============================================================

  static String toEnglish(double amount) {
    int rupees = amount.floor();

    int paisa = ((amount - rupees) * 100).round();

    // Handle rounding such as 99.999
    if (paisa == 100) {
      rupees++;
      paisa = 0;
    }

    String result;

    if (rupees == 0) {
      result = 'Zero Rupees';
    } else {
      result =
          '${_englishNumber(rupees)} Rupees';
    }

    if (paisa > 0) {
      result +=
          ' and ${_englishNumber(paisa)} Paisa';
    }

    return '$result Only';
  }

  static String _englishNumber(int number) {
    if (number == 0) {
      return 'Zero';
    }

    if (number < 0) {
      return 'Minus ${_englishNumber(-number)}';
    }

    List<String> parts = [];

    // Crore
    if (number >= 10000000) {
      int crore = number ~/ 10000000;

      parts.add(
        '${_englishNumber(crore)} Crore',
      );

      number %= 10000000;
    }

    // Lakh
    if (number >= 100000) {
      int lakh = number ~/ 100000;

      parts.add(
        '${_englishNumber(lakh)} Lakh',
      );

      number %= 100000;
    }

    // Thousand
    if (number >= 1000) {
      int thousand = number ~/ 1000;

      parts.add(
        '${_englishNumber(thousand)} Thousand',
      );

      number %= 1000;
    }

    // Hundred
    if (number >= 100) {
      int hundred = number ~/ 100;

      parts.add(
        '${_englishNumber(hundred)} Hundred',
      );

      number %= 100;
    }

    // Remaining number
    if (number > 0) {
      parts.add(
        _englishBelowHundred(number),
      );
    }

    return parts.join(' ');
  }

  static String _englishBelowHundred(
    int number,
  ) {
    const ones = [
      '',
      'One',
      'Two',
      'Three',
      'Four',
      'Five',
      'Six',
      'Seven',
      'Eight',
      'Nine',
      'Ten',
      'Eleven',
      'Twelve',
      'Thirteen',
      'Fourteen',
      'Fifteen',
      'Sixteen',
      'Seventeen',
      'Eighteen',
      'Nineteen',
    ];

    const tens = [
      '',
      '',
      'Twenty',
      'Thirty',
      'Forty',
      'Fifty',
      'Sixty',
      'Seventy',
      'Eighty',
      'Ninety',
    ];

    if (number < 20) {
      return ones[number];
    }

    int ten = number ~/ 10;

    int one = number % 10;

    if (one == 0) {
      return tens[ten];
    }

    return '${tens[ten]} ${ones[one]}';
  }

  // ============================================================
  // NEPALI
  // ============================================================

  static String toNepali(double amount) {
    int rupees = amount.floor();

    int paisa =
        ((amount - rupees) * 100).round();

    // Handle rounding
    if (paisa == 100) {
      rupees++;
      paisa = 0;
    }

    String result;

    if (rupees == 0) {
      result = 'शून्य रुपैयाँ';
    } else {
      result =
          '${_nepaliNumber(rupees)} रुपैयाँ';
    }

    if (paisa > 0) {
      result +=
          ' ${_nepaliNumber(paisa)} पैसा';
    }

    return '$result मात्र';
  }

  static String _nepaliNumber(int number) {
    if (number == 0) {
      return 'शून्य';
    }

    if (number < 0) {
      return 'ऋण ${_nepaliNumber(-number)}';
    }

    List<String> parts = [];

    // Crore
    if (number >= 10000000) {
      int crore =
          number ~/ 10000000;

      parts.add(
        '${_nepaliNumber(crore)} करोड',
      );

      number %= 10000000;
    }

    // Lakh
    if (number >= 100000) {
      int lakh =
          number ~/ 100000;

      parts.add(
        '${_nepaliNumber(lakh)} लाख',
      );

      number %= 100000;
    }

    // Thousand
    if (number >= 1000) {
      int thousand =
          number ~/ 1000;

      parts.add(
        '${_nepaliNumber(thousand)} हजार',
      );

      number %= 1000;
    }

    // Hundred
    if (number >= 100) {
      int hundred =
          number ~/ 100;

      parts.add(
        '${_nepaliNumber(hundred)} सय',
      );

      number %= 100;
    }

    // Remaining number
    if (number > 0) {
      parts.add(
        _nepaliBelowHundred(number),
      );
    }

    return parts.join(' ');
  }

  static String _nepaliBelowHundred(
    int number,
  ) {
    const numbers = [
      '',
      'एक',
      'दुई',
      'तीन',
      'चार',
      'पाँच',
      'छ',
      'सात',
      'आठ',
      'नौ',
      'दश',
      'एघार',
      'बाह्र',
      'तेह्र',
      'चौध',
      'पन्ध्र',
      'सोह्र',
      'सत्र',
      'अठार',
      'उन्नाइस',
      'बीस',
      'एक्काइस',
      'बाइस',
      'तेइस',
      'चौबीस',
      'पच्चीस',
      'छब्बीस',
      'सत्ताइस',
      'अठ्ठाइस',
      'उनन्तीस',
      'तीस',
      'एकतीस',
      'बत्तीस',
      'तेत्तीस',
      'चौँतीस',
      'पैँतीस',
      'छत्तीस',
      'सैँतीस',
      'अठतीस',
      'उनन्चालीस',
      'चालीस',
      'एकचालीस',
      'बयालीस',
      'त्रिचालीस',
      'चवालीस',
      'पैँतालीस',
      'छयालीस',
      'सच्चालीस',
      'अठचालीस',
      'उनन्चास',
      'पचास',
      'एकाउन्न',
      'बाउन्न',
      'त्रिपन्न',
      'चौवन्न',
      'पचपन्न',
      'छपन्न',
      'सन्ताउन्न',
      'अन्ठाउन्न',
      'उनन्साठी',
      'साठी',
      'एकसट्ठी',
      'बयसट्ठी',
      'त्रिसट्ठी',
      'चौंसट्ठी',
      'पैंसट्ठी',
      'छयसट्ठी',
      'सत्सट्ठी',
      'अठसट्ठी',
      'उनन्सत्तरी',
      'सत्तरी',
      'एकहत्तर',
      'बहत्तर',
      'त्रिहत्तर',
      'चौहत्तर',
      'पचहत्तर',
      'छयहत्तर',
      'सतहत्तर',
      'अठहत्तर',
      'उनासी',
      'असी',
      'एकासी',
      'बयासी',
      'त्रियासी',
      'चौरासी',
      'पचासी',
      'छयासी',
      'सतासी',
      'अठासी',
      'उनान्नब्बे',
      'नब्बे',
      'एकानब्बे',
      'बयानब्बे',
      'त्रियानब्बे',
      'चौरानब्बे',
      'पन्चानब्बे',
      'छयानब्बे',
      'सन्तानब्बे',
      'अन्ठानब्बे',
      'उनान्सय',
    ];

    return numbers[number];
  }
}