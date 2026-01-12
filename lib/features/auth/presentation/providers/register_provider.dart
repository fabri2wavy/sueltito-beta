import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart'; // ✅ Importante para formatear la fecha

import '../../domain/entities/register_request.dart';
import 'auth_provider.dart';

// --- ESTADO DEL FORMULARIO (Sin cambios) ---
class RegisterFormState {
  final String nombre;
  final String primerApellido;
  final String segundoApellido;
  final String ci;
  final String complemento;
  final String expedido;
  final DateTime? fechaNacimiento;
  final String celular;
  final String correo;
  final String nroCuentaBanco;
  final String tipoCuentaBanco;
  final List<String> pin;

  RegisterFormState({
    this.nombre = '',
    this.primerApellido = '',
    this.segundoApellido = '',
    this.ci = '',
    this.complemento = '',
    this.expedido = '',
    this.fechaNacimiento,
    this.celular = '',
    this.correo = '',
    this.nroCuentaBanco = '',
    this.tipoCuentaBanco = '',
    this.pin = const ['', '', '', ''],
  });

  RegisterFormState copyWith({
    String? nombre,
    String? primerApellido,
    String? segundoApellido,
    String? ci,
    String? complemento,
    String? expedido,
    DateTime? fechaNacimiento,
    String? celular,
    String? correo,
    String? nroCuentaBanco,
    String? tipoCuentaBanco,
    List<String>? pin,
  }) {
    return RegisterFormState(
      nombre: nombre ?? this.nombre,
      primerApellido: primerApellido ?? this.primerApellido,
      segundoApellido: segundoApellido ?? this.segundoApellido,
      ci: ci ?? this.ci,
      complemento: complemento ?? this.complemento,
      expedido: expedido ?? this.expedido,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      celular: celular ?? this.celular,
      correo: correo ?? this.correo,
      nroCuentaBanco: nroCuentaBanco ?? this.nroCuentaBanco,
      tipoCuentaBanco: tipoCuentaBanco ?? this.tipoCuentaBanco,
      pin: pin ?? this.pin,
    );
  }

  bool get isValid {
    return nombre.isNotEmpty &&
        primerApellido.isNotEmpty &&
        ci.isNotEmpty &&
        expedido.isNotEmpty &&
        fechaNacimiento != null &&
        celular.isNotEmpty &&
        correo.isNotEmpty &&
        pin.every((p) => p.isNotEmpty);
  }
}

// ✅ Notifier Corregido
class RegisterFormNotifier extends Notifier<RegisterFormState> {
  @override
  RegisterFormState build() {
    return RegisterFormState();
  }

  void updateNombre(String value) => state = state.copyWith(nombre: value);
  void updatePrimerApellido(String value) => state = state.copyWith(primerApellido: value);
  void updateSegundoApellido(String value) => state = state.copyWith(segundoApellido: value);
  void updateCI(String value) => state = state.copyWith(ci: value);
  void updateComplemento(String value) => state = state.copyWith(complemento: value);
  void updateExpedido(String value) => state = state.copyWith(expedido: value);
  void updateFechaNacimiento(DateTime value) => state = state.copyWith(fechaNacimiento: value);
  void updateCelular(String value) => state = state.copyWith(celular: value);
  void updateCorreo(String value) => state = state.copyWith(correo: value);
  void updateNroCuentaBanco(String value) => state = state.copyWith(nroCuentaBanco: value);
  void updateTipoCuentaBanco(String value) => state = state.copyWith(tipoCuentaBanco: value);

  void updatePin(int index, String value) {
    final newPin = List<String>.from(state.pin);
    newPin[index] = value;
    state = state.copyWith(pin: newPin);
  }

  void reset() => state = RegisterFormState();

  // ✅ CORRECCIÓN 1: Eliminamos los '??' redundantes en Android
  Future<Map<String, dynamic>> _getDeviceInfo(BuildContext context) async {
    final deviceInfo = DeviceInfoPlugin();

    String sistemaOperativo = '';
    String version = '';
    String marca = '';
    String modelo = '';
    String identificador = '';
    String imei = '359881084526473'; // Default por privacidad
    String bluetooth = '00:1A:7D:DA:71:13'; // Default
    double lat = -16.500000;
    double lon = -68.150000;
    String dimension = '';

    try {
      if (Platform.isAndroid) {
        sistemaOperativo = 'Android';
        final info = await deviceInfo.androidInfo;
        
        // CORREGIDO: Estos campos ya son String no nulos en device_info_plus 10+
        version = info.version.release; 
        marca = info.brand;
        modelo = info.model;
        identificador = 'android_${info.version.sdkInt}';
        
        if (info.id.isNotEmpty) imei = info.id; 
        bluetooth = 'BT-Android-${info.id}';

      } else if (Platform.isIOS) {
        sistemaOperativo = 'iOS';
        final info = await deviceInfo.iosInfo;
        version = info.systemVersion;
        marca = 'Apple';
        modelo = info.utsname.machine;
        identificador = 'ios_${info.systemVersion}';
        if (info.identifierForVendor != null) imei = info.identifierForVendor!;
        bluetooth = 'BT-iOS-${info.identifierForVendor ?? "unknown"}';
      }
    } catch (e) {
      print('[DEBUG] Error info dispositivo: $e');
    }

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition();
        lat = pos.latitude;
        lon = pos.longitude;
      }
    } catch (_) {}

    try {
      final mq = MediaQuery.of(context);
      dimension = "${mq.size.width.toInt()}x${mq.size.height.toInt()} px";
    } catch (_) {}

    return {
      'sistemaOperativo': sistemaOperativo,
      'version': version,
      'marca': marca,
      'modelo': modelo,
      'identificador': identificador,
      'imei': imei,
      'bluetooth': bluetooth,
      'latitud': lat.toString(),
      'longitud': lon.toString(),
      'dimension': dimension,
    };
  }

  // ✅ CORRECCIÓN 2: Lógica de envío limpia
  Future<void> submitRegister(BuildContext context) async {
    if (!state.isValid) {
      throw Exception('Por favor completa todos los campos requeridos');
    }

    final deviceData = await _getDeviceInfo(context);

    // Formatear fecha correctamente (YYYY-MM-DD)
    final fechaFormat = DateFormat('yyyy-MM-dd').format(state.fechaNacimiento!);

    final request = RegisterRequest(
      nombre: state.nombre,
      primerApellido: state.primerApellido,
      // Si está vacío, enviamos null (importante para el backend)
      segundoApellido: state.segundoApellido.isNotEmpty ? state.segundoApellido : null,
      nroDocumento: state.ci,
      tipoDocumento: 'CI',
      // Si está vacío, enviamos null
      complemento: state.complemento.isNotEmpty ? state.complemento : null,
      expedido: state.expedido,
      fechaNacimiento: fechaFormat,
      celular: state.celular,
      correo: state.correo,
      
      nroCuenta: '4444', 
      // Aquí eliminamos el '??' porque state.nroCuentaBanco nunca es null
      nroCuentaBanco: state.nroCuentaBanco.isNotEmpty 
          ? state.nroCuentaBanco 
          : state.celular,
      tipoCuentaBanco: state.tipoCuentaBanco.isNotEmpty 
          ? state.tipoCuentaBanco 
          : 'YAPE',
          
      pin: state.pin.join(),
      
      // Datos del dispositivo
      numeroBluetooth: deviceData['bluetooth'] ?? '',
      numeroImei: deviceData['imei'] ?? '',
      sistemaOperativo: deviceData['sistemaOperativo'] ?? '',
      identificadorSistemaOperativo: deviceData['identificador'] ?? '',
      versionSistemaOperativo: deviceData['version'] ?? '',
      marca: deviceData['marca'] ?? '',
      modelo: deviceData['modelo'] ?? '',
      tipoDispositivo: 'Móvil',
      dimensionPantalla: deviceData['dimension'] ?? '',
      latitud: deviceData['latitud'] ?? '0.0',
      longitud: deviceData['longitud'] ?? '0.0',
      
      remember: false,
    );

    await ref.read(authProvider.notifier).register(request);
  }
}

final registerFormProvider =
    NotifierProvider<RegisterFormNotifier, RegisterFormState>(
      RegisterFormNotifier.new,
    );