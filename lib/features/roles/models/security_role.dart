import 'package:flutter/material.dart';

enum SecurityClassification {
  standard,
  high,
  critical;

  String get label {
    switch (this) {
      case SecurityClassification.standard:
        return 'Standard';
      case SecurityClassification.high:
        return 'High';
      case SecurityClassification.critical:
        return 'Critical';
    }
  }

  Color get badgeBgColor {
    switch (this) {
      case SecurityClassification.standard:
        return const Color(0xFFEDEDF4);
      case SecurityClassification.high:
        return const Color(0x1A0051D5);
      case SecurityClassification.critical:
        return const Color(0xFF000000);
    }
  }

  Color get badgeTextColor {
    switch (this) {
      case SecurityClassification.standard:
        return const Color(0xFF45464D);
      case SecurityClassification.high:
        return const Color(0xFF0051D5);
      case SecurityClassification.critical:
        return const Color(0xFFFFFFFF);
    }
  }
}

enum RoleDepartment {
  operations('Plant Operations & Extrusion'),
  metallurgyQc('Metallurgy & Quality Control'),
  logistics('Commercial Dispatch & Logistics'),
  governance('Executive Governance');

  final String title;
  const RoleDepartment(this.title);
}

class GrantedAuthorization {
  final String description;
  final bool isWarning;
  final bool isCritical;
  final IconData icon;

  const GrantedAuthorization({
    required this.description,
    this.isWarning = false,
    this.isCritical = false,
    this.icon = Icons.check_circle,
  });
}

enum CapabilityType {
  read,
  write,
  approve,
  admin;

  String get title {
    switch (this) {
      case CapabilityType.read:
        return 'READ';
      case CapabilityType.write:
        return 'WRITE';
      case CapabilityType.approve:
        return 'APPROVE';
      case CapabilityType.admin:
        return 'ADMIN';
    }
  }
}

class CapabilityScope {
  final CapabilityType type;
  final String label;
  final bool isGranted;
  final bool isLocked;
  final bool isCritical;

  const CapabilityScope({
    required this.type,
    required this.label,
    required this.isGranted,
    this.isLocked = false,
    this.isCritical = false,
  });

  CapabilityScope copyWith({
    CapabilityType? type,
    String? label,
    bool? isGranted,
    bool? isLocked,
    bool? isCritical,
  }) {
    return CapabilityScope(
      type: type ?? this.type,
      label: label ?? this.label,
      isGranted: isGranted ?? this.isGranted,
      isLocked: isLocked ?? this.isLocked,
      isCritical: isCritical ?? this.isCritical,
    );
  }
}

class SecurityRole {
  final String id;
  final String name;
  final RoleDepartment department;
  final SecurityClassification classification;
  final int memberCount;
  final String scopeDescription;
  final List<String> previewTags;
  final List<String> highlightedTags;
  final List<GrantedAuthorization> grantedAuthorizations;
  final Map<CapabilityType, CapabilityScope> capabilities;
  final String auditNote;
  final bool requiresFido2;
  final IconData iconData;
  final Color iconBgColor;
  final Color iconColor;
  final List<String> searchKeywords;

  const SecurityRole({
    required this.id,
    required this.name,
    required this.department,
    required this.classification,
    required this.memberCount,
    required this.scopeDescription,
    required this.previewTags,
    this.highlightedTags = const [],
    required this.grantedAuthorizations,
    required this.capabilities,
    required this.auditNote,
    this.requiresFido2 = false,
    required this.iconData,
    required this.iconBgColor,
    required this.iconColor,
    this.searchKeywords = const [],
  });

  SecurityRole copyWith({
    String? id,
    String? name,
    RoleDepartment? department,
    SecurityClassification? classification,
    int? memberCount,
    String? scopeDescription,
    List<String>? previewTags,
    List<String>? highlightedTags,
    List<GrantedAuthorization>? grantedAuthorizations,
    Map<CapabilityType, CapabilityScope>? capabilities,
    String? auditNote,
    bool? requiresFido2,
    IconData? iconData,
    Color? iconBgColor,
    Color? iconColor,
    List<String>? searchKeywords,
  }) {
    return SecurityRole(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      classification: classification ?? this.classification,
      memberCount: memberCount ?? this.memberCount,
      scopeDescription: scopeDescription ?? this.scopeDescription,
      previewTags: previewTags ?? this.previewTags,
      highlightedTags: highlightedTags ?? this.highlightedTags,
      grantedAuthorizations: grantedAuthorizations ?? this.grantedAuthorizations,
      capabilities: capabilities ?? this.capabilities,
      auditNote: auditNote ?? this.auditNote,
      requiresFido2: requiresFido2 ?? this.requiresFido2,
      iconData: iconData ?? this.iconData,
      iconBgColor: iconBgColor ?? this.iconBgColor,
      iconColor: iconColor ?? this.iconColor,
      searchKeywords: searchKeywords ?? this.searchKeywords,
    );
  }
}
