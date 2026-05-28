import 'package:flutter/material.dart';
import '../../../domain/models/user_model.dart';
import '../common/custom_button.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEditProfile;
  final VoidCallback? onSettings;

  const ProfileHeader({
    Key? key,
    required this.user,
    this.onEditProfile,
    this.onSettings,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: theme.primaryColor,
                backgroundImage: user.photoUrl != null
                    ? NetworkImage(user.photoUrl!)
                    : null,
                child: user.photoUrl == null
                    ? Text(
                        user.name?.substring(0, 1).toUpperCase() ?? 'U',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name ?? 'Usuario',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildStatItem(
                          context,
                          Icons.electric_car,
                          '${user.vehicles.length} vehículos',
                        ),
                        const SizedBox(width: 16),
                        _buildStatItem(
                          context,
                          Icons.credit_card,
                          '${user.savedPaymentMethods.length} métodos de pago',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onSettings ?? () {},
                icon: const Icon(Icons.settings),
                color: theme.primaryColor,
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Editar Perfil',
            onPressed: onEditProfile ?? () {},
            type: ButtonType.outline,
            isFullWidth: true,
            icon: Icons.edit,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, IconData icon, String text) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: theme.primaryColor,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
