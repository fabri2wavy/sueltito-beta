import 'package:sueltito/features/auth/domain/entities/profile_change_response.dart';
import 'package:sueltito/features/auth/domain/entities/add_profile_response.dart';

import '../../domain/entities/auth_response.dart';
import '../../domain/entities/register_request.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_ds.dart';
import '../datasources/auth_remote_ds.dart';
import '../models/register_request_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<AuthResponse> login(String celular) async {
    final responseModel = await remoteDataSource.login(celular);

    // ✅ CORRECCIÓN: Solo guardamos si el backend dice que todo salió bien
    if (responseModel.continuarFlujo) {
       await localDataSource.saveUser(responseModel.usuario as UserModel);
    }

    return responseModel.toEntity();
  }

  @override
  Future<AuthResponse> register(RegisterRequest request) async {
    final requestModel = RegisterRequestModel.fromEntity(request);
    final responseModel = await remoteDataSource.register(requestModel);

    // ✅ CORRECCIÓN CRÍTICA:
    // Si continuarFlujo es false (ej: "El usuario ya existe"),
    // responseModel.usuario es el "Dummy User" vacío.
    // ¡NO debemos guardarlo en la base de datos local!
    if (responseModel.continuarFlujo) {
      await localDataSource.saveUser(responseModel.usuario as UserModel);
    }

    return responseModel.toEntity();
  }

  @override
  Future<void> logout() async {
    await localDataSource.clearAuth();
  }

  @override
  Future<void> saveUser(User user) async {
    final model = UserModel.fromEntity(user);
    await localDataSource.saveUser(model);
  }

  @override
  Future<bool> isAuthenticated() async {
    return await localDataSource.isAuthenticated();
  }
  
  // ... (El resto de métodos changeProfile y addProfile están bien, 
  // pero asegúrate de que también validen antes de guardar si es necesario)
  
  @override
  Future<ProfileChangeResponse> changeProfile(String userId, String newProfile) async {
    final responseModel = await remoteDataSource.changeProfile(userId, newProfile);
    
    // Aquí asumimos que si no lanza error, es éxito, pero si tu responseModel
    // tiene un campo de éxito, úsalo.
    final userModel = await localDataSource.getUser();
    if (userModel != null) {
      final updatedUser = userModel.copyWith(
        perfiles: [newProfile], 
      );
      await localDataSource.saveUser(updatedUser);
    }

    return responseModel.toEntity();
  }

  @override
  Future<AddProfileResponse> addProfile(String userId, String cuenta, String tipoCuenta) async {
    final responseModel = await remoteDataSource.addProfile(userId, cuenta, tipoCuenta);

    final userModel = await localDataSource.getUser();
    if (userModel != null) {
      final perfilList = responseModel.perfil.map((p) => p.perfil).toList();
      final updatedPerfiles = <String>{...userModel.perfiles, ...perfilList}.toList();
      final updatedUser = userModel.copyWith(perfiles: updatedPerfiles);
      await localDataSource.saveUser(updatedUser);
    }

    return responseModel.toEntity();
  }

  @override
  Future<User?> getCurrentUser() async {
    final userModel = await localDataSource.getUser();
    return userModel?.toEntity();
  }
}