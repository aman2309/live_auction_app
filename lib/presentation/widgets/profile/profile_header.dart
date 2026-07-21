import 'package:flutter/material.dart';
import '../common/avatar_widget.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String? photoURL;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.photoURL,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AvatarWidget(
          photoURL: photoURL,
          name: name,
          radius: 50,
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          email,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
        ),
      ],
    );
  }
}
