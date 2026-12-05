import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:barbearia_pacheco/features/auth/models/user_model.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final AuthResponse response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'role': 'client'},
      );

      final String? userId = response.user?.id;
      if (userId == null) {
        throw Exception("Falha ao gerar ID do usuário no cadastro.");
      }

      return UserModel(id: userId, name: name, email: email, role: 'client');
    } catch (error) {
      throw Exception("Erro no cadastro: $error");
    }
  }

  @override
  Future<void> updateName({
    required String userId,
    required String newName,
  }) async {
    try {
      await _supabaseClient
          .from('users')
          .update({'name': newName})
          .eq('id', userId);
    } catch (error) {
      throw Exception("Erro ao atualizar o nome no banco: $error");
    }
  }

  @override
  Future<void> updateActiveStatus({
    required String userId,
    required bool isActive,
  }) async {
    try {
      await _supabaseClient
          .from('users')
          .update({'is_active': isActive})
          .eq('id', userId);
    } catch (error) {
      throw Exception("Erro ao atualizar o status: $error");
    }
  }

  @override
  Future<List<UserModel>> listClients() async {
    final rows = await _supabaseClient
        .from('users')
        .select()
        .eq('role', 'client')
        .order('name');

    return (rows as List)
        .map((row) => UserModel.fromJson(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  @override
  Future<void> promoteClientToBarber(String userId) async {
    await _supabaseClient.rpc(
      'promote_client_to_barber',
      params: {'p_user_id': userId},
    );
  }

  @override
  Future<void> resetPassword(String email) async {
    await _supabaseClient.auth.resetPasswordForEmail(email.trim());
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final AuthResponse response = await _supabaseClient.auth
          .signInWithPassword(email: email, password: password);

      final String? userId = response.user?.id;
      if (userId == null) {
        throw Exception("Usuário autenticado inválido.");
      }

      final Map<String, dynamic> userData = await _supabaseClient
          .from('users')
          .select()
          .eq('id', userId)
          .single();

      return UserModel.fromJson(userData);
    } catch (error) {
      throw Exception("Erro no login: $error");
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (error) {
      throw Exception("Erro ao deslogar: $error");
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final User? currentUser = _supabaseClient.auth.currentUser;
    if (currentUser == null) return null;

    try {
      final Map<String, dynamic> userData = await _supabaseClient
          .from('users')
          .select()
          .eq('id', currentUser.id)
          .single();

      return UserModel.fromJson(userData);
    } catch (_) {
      throw const AuthProfileException();
    }
  }
}
