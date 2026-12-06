import 'package:flutter/material.dart';

class CatalogVariable {
  final String name;
  final String label;
  final String type;
  final bool mandatory;
  final List<String>? choices;

  const CatalogVariable({
    required this.name,
    required this.label,
    required this.type,
    this.mandatory = false,
    this.choices,
  });
}

class CatalogItem {
  final String id;
  final String name;
  final String category;
  final String description;
  final IconData icon;
  final List<CatalogVariable> variables;
  final String fulfillmentGroup;
  final bool approvalRequired;

  const CatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
    required this.variables,
    required this.fulfillmentGroup,
    this.approvalRequired = true,
  });
}
