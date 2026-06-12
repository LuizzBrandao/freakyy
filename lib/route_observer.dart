import 'package:flutter/material.dart';

/// Observador de rotas usado para detectar quando o usuário retorna à tela
/// principal, permitindo atualizar o histórico automaticamente.
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();
