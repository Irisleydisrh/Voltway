import 'package:equatable/equatable.dart';

abstract class WelcomeEvent extends Equatable {
  const WelcomeEvent();

  @override
  List<Object> get props => [];
}

class LoadWelcomeData extends WelcomeEvent {}

class NavigateToLogin extends WelcomeEvent {}

class NavigateToRegister extends WelcomeEvent {}
