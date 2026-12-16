import 'package:flutter/material.dart';
import 'package:sa_salasa/data/sample_data.dart';
import 'package:sa_salasa/models/salas_model.dart';
import 'package:sa_salasa/models/user_model.dart';
import 'package:sa_salasa/services/id_generator.dart';

class SalasProvider with ChangeNotifier {
  final List<SalasModel> _salasi = List.of(SampleData.salasi);

  List<SalasModel> get allSalasi => List.unmodifiable(_salasi);

  List<SalasModel> get approvedSalasi =>
      _salasi.where((s) => s.status == SalasStatus.approved).toList();

  List<SalasModel> get pendingSalasi =>
      _salasi.where((s) => s.status == SalasStatus.pending).toList();

  Set<String> get approvedSalasIds => approvedSalasi.map((s) => s.id).toSet();

  // Neodobren salaš vide samo administrator i vlasnik.
  bool isVisibleTo(SalasModel salas, UserModel? user) {
    if (salas.status == SalasStatus.approved) return true;
    if (user == null) return false;
    return user.role == UserRole.admin || user.id == salas.ownerId;
  }

  // Odobreni salaši; oni iz preferredCity idu prvi.
  List<SalasModel> approvedSalasiSorted({String? preferredCity}) {
    final city = preferredCity?.trim().toLowerCase() ?? '';
    final list = approvedSalasi;
    if (city.isEmpty) return list;
    final fromCity = list.where((s) => s.city.toLowerCase() == city);
    final others = list.where((s) => s.city.toLowerCase() != city);
    return [...fromCity, ...others];
  }

  // Pretraga odobrenih salaša po nazivu i gradu.
  List<SalasModel> searchApproved(String text) {
    final query = text.trim().toLowerCase();
    if (query.isEmpty) return approvedSalasi;
    return approvedSalasi
        .where(
          (s) =>
              s.name.toLowerCase().contains(query) ||
              s.city.toLowerCase().contains(query),
        )
        .toList();
  }

  SalasModel? findById(String salasId) {
    for (final salas in _salasi) {
      if (salas.id == salasId) return salas;
    }
    return null;
  }

  SalasModel? findByOwner(String ownerId) {
    for (final salas in _salasi) {
      if (salas.ownerId == ownerId) return salas;
    }
    return null;
  }

  // Novi salaš čeka odobrenje administratora.
  Future<SalasModel> openSalas({
    required String ownerId,
    required String name,
    required String description,
    required String city,
    required String address,
    required String phone,
    required bool offersPickup,
    required bool offersDelivery,
    double? latitude,
    double? longitude,
  }) async {
    final salas = SalasModel(
      id: IdGenerator.next('s'),
      ownerId: ownerId,
      name: name.trim(),
      description: description.trim(),
      city: city.trim(),
      address: address.trim(),
      phone: phone.trim(),
      offersPickup: offersPickup,
      offersDelivery: offersDelivery,
      latitude: latitude,
      longitude: longitude,
      status: SalasStatus.pending,
      createdAt: DateTime.now(),
    );
    _salasi.add(salas);
    notifyListeners();
    return salas;
  }

  Future<void> updateSalas(SalasModel salas) async {
    final index = _salasi.indexWhere((s) => s.id == salas.id);
    if (index == -1) return;
    _salasi[index] = salas;
    notifyListeners();
  }

  Future<void> approveSalas(String salasId) =>
      _setStatus(salasId, SalasStatus.approved);

  Future<void> rejectSalas(String salasId) =>
      _setStatus(salasId, SalasStatus.rejected);

  Future<void> deleteSalas(String salasId) async {
    _salasi.removeWhere((s) => s.id == salasId);
    notifyListeners();
  }

  Future<void> _setStatus(String salasId, SalasStatus status) async {
    final salas = findById(salasId);
    if (salas == null) return;
    await updateSalas(salas.copyWith(status: status));
  }
}
