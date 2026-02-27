import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:commerce_app/presentation/bloc/order_bloc.dart';

class CreateOrderScreen extends StatelessWidget {
  const CreateOrderScreen({
    super.key,
    this.userId = 1,
    this.serviceId = 42,
  });

  final int userId;
  final int serviceId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Создание заказа')),
      body: BlocConsumer<OrderBloc, OrderState>(
        listener: _blocListener,
        builder: (context, state) => _OrderBody(
          state: state,
          onSubmit: () => context.read<OrderBloc>().add(
                SubmitOrderEvent(userId: userId, serviceId: serviceId),
              ),
          onRetry: () => context.read<OrderBloc>().add(
                RetryOrderEvent(userId: userId, serviceId: serviceId),
              ),
        ),
      ),
    );
  }

  void _blocListener(BuildContext context, OrderState state) {
    if (state is OrderSuccessState) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Заказ #${state.order.orderId} создан. '
            'Статус: ${state.order.status}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}

class _OrderBody extends StatelessWidget {
  const _OrderBody({
    required this.state,
    required this.onSubmit,
    required this.onRetry,
  });

  final OrderState state;
  final VoidCallback onSubmit;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (state is OrderLoadingState) ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Создаём заказ…',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
            if (state is OrderSuccessState) ...[
              const Icon(Icons.check_circle, color: Colors.green, size: 64),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Заказ #${(state as OrderSuccessState).order.orderId} создан!\n'
                  'Статус: ${(state as OrderSuccessState).order.status}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if ((state as OrderSuccessState).order.paymentUrl != null) ...[
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Ссылка на оплату: '
                    '${(state as OrderSuccessState).order.paymentUrl}',
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ],
            if (state is OrderErrorState) ...[
              const Icon(Icons.error_outline, color: Colors.red, size: 64),
              const SizedBox(height: 12),
              Text(
                (state as OrderErrorState).errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить'),
                onPressed: onRetry,
              ),
            ],
            if (state is OrderInitialState || state is OrderSuccessState) ...[
              const SizedBox(height: 32),
              FilledButton(
                onPressed: onSubmit,
                child: const Text('Создать заказ'),
              ),
            ],
            if (state is OrderLoadingState) ...[
              const SizedBox(height: 32),
              FilledButton(
                onPressed: null,
                child: const Text('Создать заказ'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
