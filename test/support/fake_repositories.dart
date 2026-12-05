import 'dart:async';
import 'dart:typed_data';

import 'package:barbearia_pacheco/features/appointments/data/appointment_repository.dart';
import 'package:barbearia_pacheco/features/appointments/models/appointment_model.dart';
import 'package:barbearia_pacheco/features/auth/data/auth_repository.dart';
import 'package:barbearia_pacheco/features/auth/models/user_model.dart';
import 'package:barbearia_pacheco/features/config/data/media_repository.dart';
import 'package:barbearia_pacheco/features/config/data/service_repository.dart';
import 'package:barbearia_pacheco/features/config/models/service_model.dart';
import 'package:barbearia_pacheco/features/config/models/shop_branding.dart';

UserModel sampleUser({
  String id = 'user-1',
  String name = 'Ana Costa',
  String email = 'ana@example.com',
  String role = 'client',
  bool isActive = true,
}) {
  return UserModel(
    id: id,
    name: name,
    email: email,
    role: role,
    isActive: isActive,
  );
}

class FakeAuthRepository implements AuthRepository {
  UserModel user = sampleUser();
  UserModel? currentUser = sampleUser();
  Object? signInError;
  Object? signUpError;
  Object? resetError;
  Object? currentUserError;
  Completer<UserModel?>? currentUserGate;

  String? lastSignInEmail;
  String? lastSignInPassword;
  String? lastSignUpName;
  String? lastSignUpEmail;
  String? lastSignUpPassword;
  String? lastSignUpRole;
  String? lastResetEmail;
  String? updatedUserId;
  String? updatedName;
  bool? updatedActive;
  bool signedOut = false;
  List<UserModel> clients = [];
  String? promotedUserId;
  Object? listClientsError;
  Object? promoteError;

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    lastSignInEmail = email;
    lastSignInPassword = password;
    if (signInError != null) throw signInError!;
    return user;
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    lastSignUpName = name;
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    lastSignUpRole = role;
    if (signUpError != null) throw signUpError!;
    return user;
  }

  @override
  Future<void> resetPassword(String email) async {
    lastResetEmail = email;
    if (resetError != null) throw resetError!;
  }

  @override
  Future<UserModel?> getCurrentUser() {
    final gate = currentUserGate;
    if (gate != null) return gate.future;
    if (currentUserError != null) return Future.error(currentUserError!);
    return Future.value(currentUser);
  }

  @override
  Future<void> updateName({
    required String userId,
    required String newName,
  }) async {
    updatedUserId = userId;
    updatedName = newName;
  }

  @override
  Future<void> updateActiveStatus({
    required String userId,
    required bool isActive,
  }) async {
    updatedUserId = userId;
    updatedActive = isActive;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
  }

  @override
  Future<List<UserModel>> listClients() async {
    if (listClientsError != null) throw listClientsError!;
    return clients.where((client) => client.role == 'client').toList();
  }

  @override
  Future<void> promoteClientToBarber(String userId) async {
    promotedUserId = userId;
    if (promoteError != null) throw promoteError!;
    clients = [
      for (final client in clients)
        if (client.id == userId)
          client.copyWith(role: 'barber', isActive: true)
        else
          client,
    ];
  }
}

class FakeMediaRepository implements MediaRepository {
  ShopBranding branding = const ShopBranding();
  Object? fetchError;
  Object? uploadError;
  String? lastAvatarUserId;
  String? lastAvatarMime;
  int avatarUploads = 0;
  int logoUploads = 0;
  int backgroundUploads = 0;

  @override
  Future<ShopBranding> fetchBranding() async {
    if (fetchError != null) throw fetchError!;
    return branding;
  }

  @override
  Future<String> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    lastAvatarUserId = userId;
    lastAvatarMime = mimeType;
    avatarUploads++;
    if (uploadError != null) throw uploadError!;
    return 'https://cdn.example/avatar.png';
  }

  @override
  Future<ShopBranding> uploadLogo({
    required Uint8List bytes,
    required String mimeType,
  }) async {
    logoUploads++;
    if (uploadError != null) throw uploadError!;
    branding = branding.copyWith(logoUrl: 'https://cdn.example/logo.png');
    return branding;
  }

  @override
  Future<ShopBranding> uploadBackground({
    required Uint8List bytes,
    required String mimeType,
  }) async {
    backgroundUploads++;
    if (uploadError != null) throw uploadError!;
    branding = branding.copyWith(
      backgroundUrl: 'https://cdn.example/background.png',
    );
    return branding;
  }
}

class FakeAppointmentRepository implements AppointmentRepository {
  Object? actionError;
  Object? agendaError;
  String createdId = 'appt-1';
  List<Map<String, dynamic>> agenda = const [];
  List<Map<String, dynamic>> report = const [];

  AppointmentModel? lastCreated;
  String? lastCanceled;
  String? lastCompleted;
  String? lastAgendaBarberId;
  String? lastAgendaDate;
  String? blockedBarberId;
  String? blockedDate;
  String? blockedTime;
  String? walkInBarberId;
  String? walkInDate;
  String? walkInTime;
  List<String>? walkInServiceIds;
  String? walkInClientName;
  String? reportBarberId;
  DateTime? reportStart;
  DateTime? reportEnd;
  int agendaFetches = 0;

  @override
  Future<String> createAppointment(AppointmentModel appointment) async {
    if (actionError != null) throw actionError!;
    lastCreated = appointment;
    return createdId;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchBarberAgenda(
    String barberId,
    String date,
  ) async {
    agendaFetches++;
    lastAgendaBarberId = barberId;
    lastAgendaDate = date;
    if (agendaError != null) throw agendaError!;
    return agenda;
  }

  @override
  Future<void> cancelAppointment(String appointmentId) async {
    if (actionError != null) throw actionError!;
    lastCanceled = appointmentId;
  }

  @override
  Future<void> completeAppointment(String appointmentId) async {
    if (actionError != null) throw actionError!;
    lastCompleted = appointmentId;
  }

  @override
  Future<void> blockTimeSlot({
    required String barberId,
    required String date,
    required String time,
  }) async {
    if (actionError != null) throw actionError!;
    blockedBarberId = barberId;
    blockedDate = date;
    blockedTime = time;
  }

  @override
  Future<String> bookWalkInAppointment({
    required String barberId,
    required String date,
    required String time,
    required List<String> serviceIds,
    required String clientName,
  }) async {
    if (actionError != null) throw actionError!;
    walkInBarberId = barberId;
    walkInDate = date;
    walkInTime = time;
    walkInServiceIds = serviceIds;
    walkInClientName = clientName;
    return createdId;
  }

  @override
  Future<List<Map<String, dynamic>>> fetchRelatorioPeriodo({
    required String barberId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    reportBarberId = barberId;
    reportStart = startDate;
    reportEnd = endDate;
    if (actionError != null) throw actionError!;
    return report;
  }
}

class FakeServiceRepository implements ServiceRepository {
  Object? fetchError;
  Object? writeError;
  List<ServiceModel> services = const [];
  ServiceModel? lastCreated;
  ServiceModel? lastUpdated;
  String? lastDeleted;
  int fetchCalls = 0;

  @override
  Future<List<ServiceModel>> fetchServices() async {
    fetchCalls++;
    if (fetchError != null) throw fetchError!;
    return services;
  }

  @override
  Future<void> createService(ServiceModel service) async {
    if (writeError != null) throw writeError!;
    lastCreated = service;
  }

  @override
  Future<void> updateService(ServiceModel service) async {
    if (writeError != null) throw writeError!;
    lastUpdated = service;
  }

  @override
  Future<void> deleteService(String serviceId) async {
    if (writeError != null) throw writeError!;
    lastDeleted = serviceId;
  }
}
