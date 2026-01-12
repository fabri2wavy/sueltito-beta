import '../../domain/entities/auth_response.dart';
import 'user_model.dart';

class AuthResponseModel extends AuthResponse {
  AuthResponseModel({
    required super.continuarFlujo,
    required super.usuario,
    super.message,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      // 1. Lee el booleano de forma segura
      continuarFlujo: json['continuar_flujo'] as bool? ?? false,
      
      // 2. SOLUCIÓN MENSAJE: Lee 'message' O 'mensaje'. Si no hay nada, string vacío.
      message: (json['message'] ?? json['mensaje'] ?? '').toString(),
      
      // 3. SOLUCIÓN CRASH USUARIO:
      // Si 'usuario' existe, lo parsea.
      // Si es NULL (error 400), crea un usuario vacío "dummy" para no romper la app.
      usuario: json['usuario'] != null
          ? UserModel.fromJson(json['usuario'])
          : _getEmptyUser(), 
    );
  }

  // Helper para crear un usuario vacío y evitar Null Errors
  static UserModel _getEmptyUser() {
    return UserModel(
      id: '',
      nombre: '', 
      idEntPersona: '', 
      celular: '', 
      correo: '', 
      nroCuenta: '', 
      estado: '', 
      primerApellido: '', 
      segundoApellido: '', 
      nombreCompleto: '', 
      perfiles: [], 
      roles: [],
    );
  }

  Map<String, dynamic> toJson() {
    final userModel = usuario as UserModel;
    return {
      'continuar_flujo': continuarFlujo,
      'message': message,
      'usuario': userModel.toJson(),
    };
  }

  AuthResponse toEntity() {
    final userModel = usuario as UserModel;
    return AuthResponse(
      continuarFlujo: continuarFlujo,
      message: message,
      usuario: userModel.toEntity(),
    );
  }

  factory AuthResponseModel.fromEntity(AuthResponse entity) {
    return AuthResponseModel(
      continuarFlujo: entity.continuarFlujo,
      message: entity.message,
      usuario: UserModel.fromEntity(entity.usuario),
    );
  }
}