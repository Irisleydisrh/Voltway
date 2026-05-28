import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:voltway/presentation/viewmodels/payment_methods_viewmodel.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PaymentMethodsBloc()..add(LoadPaymentMethods()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Métodos de Pago'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: BlocBuilder<PaymentMethodsBloc, PaymentMethodsState>(
          builder: (context, state) {
            if (state is PaymentMethodsLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is PaymentMethodsError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            if (state is PaymentMethodsLoaded) {
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: state.paymentMethods.length,
                      itemBuilder: (context, index) {
                        final paymentMethod = state.paymentMethods[index];
                        return Dismissible(
                          key: Key(paymentMethod.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 16.0),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) {
                            context.read<PaymentMethodsBloc>().add(
                                  DeletePaymentMethod(paymentMethod.id),
                                );
                          },
                          child: ListTile(
                            leading: Image.asset(
                              'assets/images/UI/billing_icon.png',
                              width: 40,
                              height: 40,
                            ),
                            title: Text(
                              '**** **** **** ${paymentMethod.last4}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '${paymentMethod.brand} - Vence ${paymentMethod.expMonth}/${paymentMethod.expYear}',
                            ),
                            trailing: paymentMethod.isDefault
                                ? const Icon(Icons.check_circle,
                                    color: Colors.green)
                                : IconButton(
                                    icon: const Icon(Icons.more_vert),
                                    onPressed: () {
                                      showModalBottomSheet(
                                        context: context,
                                        builder: (context) => Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            ListTile(
                                              leading:
                                                  const Icon(Icons.check_circle),
                                              title: const Text(
                                                  'Establecer como predeterminado'),
                                              onTap: () {
                                                context
                                                    .read<PaymentMethodsBloc>()
                                                    .add(
                                                      SetDefaultPaymentMethod(
                                                          paymentMethod.id),
                                                    );
                                                Navigator.pop(context);
                                              },
                                            ),
                                            ListTile(
                                              leading: const Icon(Icons.delete),
                                              title: const Text('Eliminar'),
                                              onTap: () {
                                                context
                                                    .read<PaymentMethodsBloc>()
                                                    .add(
                                                      DeletePaymentMethod(
                                                          paymentMethod.id),
                                                    );
                                                Navigator.pop(context);
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
} 
