import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/domain/entities/profile.dart';
import 'package:voltway/domain/repositories/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// [ProfileViewModel] — Gestor de estado para el perfil del usuario de Voltway.
/// 
/// Se encarga de la lógica de negocio relacionada con la información del usuario,
/// incluyendo la actualización de datos, avatar y la baja del servicio.
class ProfileViewModel extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;
  final AuthRepository _authRepository;

  ProfileViewModel({
    required ProfileRepository profileRepository,
    required AuthRepository authRepository,
  })  : _profileRepository = profileRepository,
        _authRepository = authRepository,
        super(const ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfile>(_onUpdateProfile);
    on<UpdateProfileImage>(_onUpdateProfileImage);
    on<DeleteAccount>(_onDeleteAccount);
  }

  Future<void> _onLoadProfile(LoadProfile event, Emitter<ProfileState> emit) async {
    try {
      emit(const ProfileLoading());
      final result = await _profileRepository.getProfile();
      result.fold(
        (failure) => emit(ProfileError(failure.toString())),
        (profile) => emit(ProfileLoaded(profile)),
      );
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfile(UpdateProfile event, Emitter<ProfileState> emit) async {
    try {
      // In a real app we'd get the current user ID from the auth state or repository
      // For now, we'll assume we're already loaded or get it from getProfile
      final profileResult = await _profileRepository.getProfile();
      
      await profileResult.fold(
        (failure) async => emit(ProfileError(failure.toString())),
        (currentProfile) async {
          final updatedProfile = currentProfile.copyWith(
            name: event.name,
            email: event.email,
            phone: event.phone,
          );
          
          final result = await _profileRepository.updateProfile(updatedProfile);
          result.fold(
            (failure) => emit(ProfileError(failure.toString())),
            (success) {
              emit(const ProfileUpdated());
              add(const LoadProfile());
            }
          );
        },
      );
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onUpdateProfileImage(UpdateProfileImage event, Emitter<ProfileState> emit) async {
    try {
      emit(const ProfileLoading());
      
      // Since Supabase is removed, we stub the image upload.
      // In a real PostgreSQL app, this would upload to an S3 bucket or similar
      // or save the path in the database.
      final imageUrl = event.imagePath;
      
      final currentProfileResult = await _profileRepository.getProfile();
      
      await currentProfileResult.fold(
        (failure) async => emit(ProfileError(failure.toString())),
        (currentProfile) async {
          final updatedProfile = currentProfile.copyWith(imageUrl: imageUrl);
          final result = await _profileRepository.updateProfile(updatedProfile);
          
          result.fold(
            (failure) => emit(ProfileError(failure.toString())),
            (profile) {
              emit(const ProfileUpdated());
              add(const LoadProfile());
            },
          );
        },
      );
    } catch (e) {
      emit(ProfileError('Error al actualizar la imagen de perfil: $e'));
    }
  }

  Future<void> _onDeleteAccount(DeleteAccount event, Emitter<ProfileState> emit) async {
    try {
      emit(const ProfileLoading());

      // In a real app we'd get current userId. Here we use getProfile to find it.
      final profileResult = await _profileRepository.getProfile();
      
      await profileResult.fold(
        (failure) async => emit(ProfileError(failure.toString())),
        (profile) async {
          final result = await _profileRepository.deleteProfile(profile.id);
          
          await result.fold(
            (failure) async => emit(ProfileError(failure.toString())),
            (_) async {
              await _authRepository.signOut();
              emit(const ProfileDeleted());
            }
          );
        },
      );
    } catch (e) {
      emit(ProfileError('Error al eliminar la cuenta: $e'));
    }
  }
}
