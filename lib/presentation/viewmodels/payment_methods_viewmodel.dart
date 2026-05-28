import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/data/datasources/postgres_datasource.dart';
import 'package:voltway/domain/repositories/auth_repository.dart';
import 'package:voltway/injection_container.dart';

abstract class PaymentMethodsEvent extends Equatable {
  const PaymentMethodsEvent();

  @override
  List<Object> get props => [];
}

class LoadPaymentMethods extends PaymentMethodsEvent {}

class AddPaymentMethod extends PaymentMethodsEvent {
  final String paymentMethodId;

  const AddPaymentMethod(this.paymentMethodId);

  @override
  List<Object> get props => [paymentMethodId];
}

class DeletePaymentMethod extends PaymentMethodsEvent {
  final String paymentMethodId;

  const DeletePaymentMethod(this.paymentMethodId);

  @override
  List<Object> get props => [paymentMethodId];
}

class SetDefaultPaymentMethod extends PaymentMethodsEvent {
  final String paymentMethodId;

  const SetDefaultPaymentMethod(this.paymentMethodId);

  @override
  List<Object> get props => [paymentMethodId];
}

abstract class PaymentMethodsState extends Equatable {
  const PaymentMethodsState();

  @override
  List<Object> get props => [];
}

class PaymentMethodsInitial extends PaymentMethodsState {}

class PaymentMethodsLoading extends PaymentMethodsState {}

class PaymentMethodsLoaded extends PaymentMethodsState {
  final List<PaymentMethod> paymentMethods;

  const PaymentMethodsLoaded(this.paymentMethods);

  @override
  List<Object> get props => [paymentMethods];
}

class PaymentMethodsError extends PaymentMethodsState {
  final String message;

  const PaymentMethodsError(this.message);

  @override
  List<Object> get props => [message];
}

class PaymentMethod extends Equatable {
  final String id;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;
  final bool isDefault;

  const PaymentMethod({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expMonth,
    required this.expYear,
    this.isDefault = false,
  });

  @override
  List<Object> get props => [id, brand, last4, expMonth, expYear, isDefault];

  PaymentMethod copyWith({
    String? id,
    String? brand,
    String? last4,
    int? expMonth,
    int? expYear,
    bool? isDefault,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      last4: last4 ?? this.last4,
      expMonth: expMonth ?? this.expMonth,
      expYear: expYear ?? this.expYear,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class PaymentMethodsBloc extends Bloc<PaymentMethodsEvent, PaymentMethodsState> {
  final PostgresDatasource _datasource;
  final AuthRepository _authRepository;

  PaymentMethodsBloc({
    PostgresDatasource? datasource,
    AuthRepository? authRepository,
  })  : _datasource = datasource ?? getIt<PostgresDatasource>(),
        _authRepository = authRepository ?? getIt<AuthRepository>(),
        super(PaymentMethodsInitial()) {
    on<LoadPaymentMethods>(_onLoadPaymentMethods);
    on<AddPaymentMethod>(_onAddPaymentMethod);
    on<DeletePaymentMethod>(_onDeletePaymentMethod);
    on<SetDefaultPaymentMethod>(_onSetDefaultPaymentMethod);
  }

  Future<String?> _resolveCurrentUserId() async {
    final currentUser = await _authRepository.getCurrentUser();
    return currentUser?.id;
  }

  PaymentMethod _mapPaymentMethod(Map<String, dynamic> data) {
    return PaymentMethod(
      id: data['id'].toString(),
      brand: (data['brand'] as String?) ?? (data['provider'] as String?) ?? '',
      last4: (data['last4'] as String?) ?? '0000',
      expMonth: (data['expiry_month'] as int?) ?? 1,
      expYear: (data['expiry_year'] as int?) ?? DateTime.now().year,
      isDefault: (data['is_default'] as bool?) ?? false,
    );
  }

  Future<List<PaymentMethod>> _loadMethods() async {
    final userId = await _resolveCurrentUserId();
    if (userId == null) return [];

    final results = await _datasource.query(
      '''
      SELECT id, provider, brand, last4, expiry_month, expiry_year, is_default
      FROM payment_methods
      WHERE user_id = @user_id AND is_active = TRUE
      ORDER BY is_default DESC, created_at DESC
      ''',
      substitutionValues: {'user_id': userId},
    );

    return results.map((row) => _mapPaymentMethod(row.toColumnMap())).toList();
  }

  Future<void> _emitLoaded(Emitter<PaymentMethodsState> emit) async {
    final paymentMethods = await _loadMethods();
    emit(PaymentMethodsLoaded(paymentMethods));
  }

  Future<void> _onLoadPaymentMethods(
    LoadPaymentMethods event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    emit(PaymentMethodsLoading());
    try {
      await _emitLoaded(emit);
    } catch (e) {
      emit(PaymentMethodsError(e.toString()));
    }
  }

  Future<void> _onAddPaymentMethod(
    AddPaymentMethod event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        emit(const PaymentMethodsError('No authenticated user found'));
        return;
      }

      final generatedLast4 = event.paymentMethodId.length >= 4
          ? event.paymentMethodId.substring(event.paymentMethodId.length - 4)
          : event.paymentMethodId.padLeft(4, '0');

      await _datasource.query(
        '''
        INSERT INTO payment_methods (
          user_id, provider, external_id, last4, brand, expiry_month, expiry_year, is_default, is_active
        ) VALUES (
          @user_id, @provider, @external_id, @last4, @brand, @expiry_month, @expiry_year, FALSE, TRUE
        )
        ''',
        substitutionValues: {
          'user_id': userId,
          'provider': 'stripe',
          'external_id': event.paymentMethodId,
          'last4': generatedLast4,
          'brand': 'Tarjeta',
          'expiry_month': 12,
          'expiry_year': DateTime.now().year + 2,
        },
      );

      await _emitLoaded(emit);
    } catch (e) {
      emit(PaymentMethodsError(e.toString()));
    }
  }

  Future<void> _onDeletePaymentMethod(
    DeletePaymentMethod event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    try {
      await _datasource.query(
        'UPDATE payment_methods SET is_active = FALSE, updated_at = CURRENT_TIMESTAMP WHERE id = @id',
        substitutionValues: {'id': event.paymentMethodId},
      );
      await _emitLoaded(emit);
    } catch (e) {
      emit(PaymentMethodsError(e.toString()));
    }
  }

  Future<void> _onSetDefaultPaymentMethod(
    SetDefaultPaymentMethod event,
    Emitter<PaymentMethodsState> emit,
  ) async {
    try {
      final userId = await _resolveCurrentUserId();
      if (userId == null) {
        emit(const PaymentMethodsError('No authenticated user found'));
        return;
      }

      await _datasource.query(
        'UPDATE payment_methods SET is_default = FALSE, updated_at = CURRENT_TIMESTAMP WHERE user_id = @user_id',
        substitutionValues: {'user_id': userId},
      );
      await _datasource.query(
        'UPDATE payment_methods SET is_default = TRUE, updated_at = CURRENT_TIMESTAMP WHERE id = @id',
        substitutionValues: {'id': event.paymentMethodId},
      );

      await _emitLoaded(emit);
    } catch (e) {
      emit(PaymentMethodsError(e.toString()));
    }
  }
}
