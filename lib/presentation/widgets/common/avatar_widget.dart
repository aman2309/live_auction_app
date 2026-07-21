import 'package:flutter/material.dart';

class AvatarWidget extends StatelessWidget {
  final String? photoURL;
  final String? name;
  final double radius;
  final VoidCallback? onTap;

  const AvatarWidget({
    super.key,
    this.photoURL,
    this.name,
    this.radius = 24,
    this.onTap,
  });

  String get initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name![0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: radius,
      backgroundImage: photoURL != null ? NetworkImage(photoURL!) : null,
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      child: photoURL == null
          ? Text(
              initials,
              style: TextStyle(
                fontSize: radius * 0.8,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : null,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}
