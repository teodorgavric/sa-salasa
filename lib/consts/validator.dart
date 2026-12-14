class MyValidators {
  static String? nameValidator(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Unesite ime.';
    if (name.length < 2) return 'Ime mora imati najmanje 2 znaka.';
    if (name.length > 40) return 'Ime može imati najviše 40 znakova.';
    return null;
  }

  static String? emailValidator(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Unesite email adresu.';
    final regex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)*\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(email)) return 'Unesite ispravnu email adresu.';
    return null;
  }

  static String? passwordValidator(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Unesite lozinku.';
    if (password.length < 8) {
      return 'Lozinka mora imati najmanje 8 znakova.';
    }
    if (!password.contains(RegExp(r'[A-ZČĆŽŠĐ]'))) {
      return 'Lozinka mora sadržati bar jedno veliko slovo.';
    }
    if (!password.contains(RegExp(r'[a-zčćžšđ]'))) {
      return 'Lozinka mora sadržati bar jedno malo slovo.';
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return 'Lozinka mora sadržati bar jedan broj.';
    }
    // Specijalni znak je sve što nije slovo, broj ni razmak.
    if (!password.contains(RegExp(r'[^A-Za-z0-9ČĆŽŠĐčćžšđ\s]'))) {
      return 'Lozinka mora sadržati bar jedan specijalni znak.';
    }
    return null;
  }

  static String? repeatPasswordValidator({
    required String? value,
    required String? password,
  }) {
    if (value == null || value.isEmpty) return 'Ponovite lozinku.';
    if (value != password) return 'Lozinke se ne poklapaju.';
    return null;
  }

  static String? requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Polje "$fieldName" je obavezno.';
    }
    return null;
  }

  static String? priceValidator(String? value) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return 'Unesite cenu.';
    final price = double.tryParse(text);
    if (price == null) return 'Cena mora biti broj.';
    if (price <= 0) return 'Cena mora biti veća od 0.';
    return null;
  }

  static String? quantityValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Unesite količinu.';
    final quantity = int.tryParse(text);
    if (quantity == null) return 'Količina mora biti ceo broj.';
    if (quantity < 0) return 'Količina ne može biti negativna.';
    return null;
  }

  // Prihvata 06x... ili +3816x..., sa razmacima, crticama i kosim crtama.
  static String? phoneValidator(String? value) {
    final phone = value?.replaceAll(RegExp(r'[\s/-]'), '') ?? '';
    if (phone.isEmpty) return 'Unesite broj telefona.';
    if (!RegExp(r'^(\+381|0)6\d{7,8}$').hasMatch(phone)) {
      return 'Unesite ispravan broj (npr. 064 123 4567).';
    }
    return null;
  }
}
