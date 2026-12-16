import 'package:flutter/material.dart';
import 'package:sa_salasa/data/sample_data.dart';
import 'package:sa_salasa/models/user_model.dart';
import 'package:sa_salasa/services/id_generator.dart';

class UserProvider with ChangeNotifier {
  final List<UserModel> _users = List.of(SampleData.users);
  final Map<String, String> _passwords = Map.of(SampleData.passwords);

  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isGuest => _currentUser == null;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get hasSalas => _currentUser?.salasId != null;

  List<UserModel> get allUsers => List.unmodifiable(_users);

  UserModel? findById(String userId) {
    for (final user in _users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  UserModel? _findByEmail(String email) {
    final normalized = email.trim().toLowerCase();
    for (final user in _users) {
      if (user.email.toLowerCase() == normalized) return user;
    }
    return null;
  }

  // Vraća poruku greške ili null ako je prijava uspela.
  Future<String?> login(String email, String password) async {
    final user = _findByEmail(email);
    if (user == null || _passwords[user.email] != password) {
      return 'Pogrešan email ili lozinka.';
    }
    if (user.isBlocked) {
      return 'Vaš nalog je blokiran. Obratite se administratoru.';
    }
    _currentUser = user;
    notifyListeners();
    return null;
  }

  // Vraća poruku greške ili null ako je registracija uspela.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String city,
  }) async {
    if (_findByEmail(email) != null) {
      return 'Nalog sa ovom email adresom već postoji.';
    }
    final user = UserModel(
      id: IdGenerator.next('u'),
      name: name.trim(),
      email: email.trim().toLowerCase(),
      city: city.trim(),
      role: UserRole.buyer,
      createdAt: DateTime.now(),
    );
    _users.add(user);
    _passwords[user.email] = password;
    _currentUser = user;
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    _currentUser = null;
    notifyListeners();
  }

  Future<void> updateProfile({String? name, String? city}) async {
    final user = _currentUser;
    if (user == null) return;
    _replace(user.copyWith(name: name?.trim(), city: city?.trim()));
    notifyListeners();
  }

  Future<void> blockUser(String userId) => _setBlocked(userId, true);

  Future<void> unblockUser(String userId) => _setBlocked(userId, false);

  Future<void> deleteUser(String userId) async {
    final user = findById(userId);
    if (user == null) return;
    _users.removeWhere((u) => u.id == userId);
    _passwords.remove(user.email);
    if (_currentUser?.id == userId) _currentUser = null;
    notifyListeners();
  }

  // Povezuje korisnika sa salašem (null uklanja vezu); uloga prati salaš.
  Future<void> setSalasForUser(String userId, String? salasId) async {
    final user = findById(userId);
    if (user == null) return;
    var role = user.role;
    if (role != UserRole.admin) {
      role = salasId == null ? UserRole.buyer : UserRole.seller;
    }
    _replace(
      user.copyWith(
        salasId: salasId,
        clearSalasId: salasId == null,
        role: role,
      ),
    );
    notifyListeners();
  }

  Future<void> _setBlocked(String userId, bool blocked) async {
    final user = findById(userId);
    if (user == null) return;
    _replace(user.copyWith(isBlocked: blocked));
    // Blokirani korisnik se odmah odjavljuje.
    if (blocked && _currentUser?.id == userId) _currentUser = null;
    notifyListeners();
  }

  // Menja korisnika u listi i, ako je prijavljen, i currentUser.
  void _replace(UserModel updated) {
    final index = _users.indexWhere((u) => u.id == updated.id);
    if (index == -1) return;
    _users[index] = updated;
    if (_currentUser?.id == updated.id) _currentUser = updated;
  }
}
