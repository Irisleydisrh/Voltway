part of 'profile_viewmodel.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object> get props => [];
}

class LoadProfile extends ProfileEvent {
  const LoadProfile();
}

class UpdateProfile extends ProfileEvent {
  final String name;
  final String email;
  final String phone;

  const UpdateProfile({
    required this.name,
    required this.email,
    required this.phone,
  });

  @override
  List<Object> get props => [name, email, phone];
}

class UpdateProfileImage extends ProfileEvent {
  final String imagePath;

  const UpdateProfileImage(this.imagePath);

  @override
  List<Object> get props => [imagePath];
}

class DeleteAccount extends ProfileEvent {
  const DeleteAccount();
} 
