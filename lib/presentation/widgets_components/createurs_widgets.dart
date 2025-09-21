import 'dart:convert';

import 'package:flutter/material.dart';

import '../../data/models/createur.dart';
import '../../domain/entities/createur_model.dart';

enum CreateurDisplayMode {
  compact,
  detailed,
}

class CreateurWidget extends StatelessWidget {
  final Createur createur;
  final VoidCallback? onTap;
  final CreateurDisplayMode mode;

  const CreateurWidget({
    Key? key,
    required this.createur,
    this.onTap,
    this.mode = CreateurDisplayMode.compact,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    switch (mode) {
      case CreateurDisplayMode.compact:
        return _buildCompactWidget(context);
      case CreateurDisplayMode.detailed:
        return _buildDetailedWidget(context);
    }
  }

  Widget _buildCompactWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: NetworkImage(createur.logo),
              fit: BoxFit.cover,
            ),
            border: Border.all(
              color: Color(0xff588470).withOpacity(0.3),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }
//border: 1px solid #588470
  Widget _buildDetailedWidget(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: NetworkImage(createur.logo),
        radius: 30,
      ),
      title: Text(
        createur.entreprise,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(createur.pays),
          // Text(createur.email),
        ],
      ),
      onTap: onTap,
    );
  }
}
