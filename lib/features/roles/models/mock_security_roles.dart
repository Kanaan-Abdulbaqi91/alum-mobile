import 'package:flutter/material.dart';
import 'security_role.dart';

final List<SecurityRole> kDefaultSecurityRoles = [
  // 1. Plant Supervisor
  const SecurityRole(
    id: 'role-supervisor',
    name: 'Plant Supervisor',
    department: RoleDepartment.operations,
    classification: SecurityClassification.high,
    memberCount: 8,
    scopeDescription: 'Full Floor Control',
    previewTags: ['Live Telemetry', 'SCADA Press', 'Shift Sign-Off', '+1 more'],
    iconData: Icons.precision_manufacturing,
    iconBgColor: Color(0x1A0051D5), // bg-secondary/10
    iconColor: Color(0xFF0051D5), // text-secondary
    searchKeywords: ['telemetry', 'scada', 'po', 'override', 'floor', 'shift', 'supervision'],
    grantedAuthorizations: [
      GrantedAuthorization(
        description: 'Live telemetry override & calibration bypass',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'SCADA primary extrusion press sequencing',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Shift handover inspection final sign-off',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Urgent raw billet PO auto-drafting',
        icon: Icons.check_circle,
      ),
    ],
    capabilities: {
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: 'Unrestricted',
        isGranted: true,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: 'Line Override',
        isGranted: true,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: 'Floor Level',
        isGranted: true,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: 'Locked',
        isGranted: false,
        isLocked: true,
      ),
    },
    auditNote: 'Last policy audit: 3 days ago',
  ),

  // 2. Press Operator
  const SecurityRole(
    id: 'role-operator',
    name: 'Press Operator',
    department: RoleDepartment.operations,
    classification: SecurityClassification.standard,
    memberCount: 24,
    scopeDescription: 'Machine Operations',
    previewTags: ['Billet Intake', 'Temp Logging', 'Scrap Ledger', 'E-Halt Req'],
    highlightedTags: ['E-Halt Req'],
    iconData: Icons.tune,
    iconBgColor: Color(0xFFEDEDF4), // bg-surface-container
    iconColor: Color(0xFF45464D), // text-on-surface-variant
    searchKeywords: ['machine', 'operations', 'billet', 'halt', 'scrap', 'line', 'temperature', 'press'],
    grantedAuthorizations: [
      GrantedAuthorization(
        description: 'Raw billet barcode intake and staging scan',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Profile die and extrusion line temp logging',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Scrap container weighbridge weight entry',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Immediate emergency mechanical halt request',
        icon: Icons.warning_amber_rounded,
        isWarning: true,
      ),
    ],
    capabilities: {
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: 'Line Specs',
        isGranted: true,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: 'Shift Data',
        isGranted: true,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: 'Locked',
        isGranted: false,
        isLocked: true,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: 'Locked',
        isGranted: false,
        isLocked: true,
      ),
    },
    auditNote: 'Assigned via Operator Pool 01',
  ),

  // 3. Quality Control Lead
  const SecurityRole(
    id: 'role-qc',
    name: 'Quality Control Lead',
    department: RoleDepartment.metallurgyQc,
    classification: SecurityClassification.high,
    memberCount: 6,
    scopeDescription: 'Inspection & Clearance',
    previewTags: ['Optical Sign-Off', 'Heat Lot Clear', 'Lab Cert Issue'],
    iconData: Icons.biotech,
    iconBgColor: Color(0xFFF3E8FF), // bg-purple-100
    iconColor: Color(0xFF6B21A8), // text-purple-800
    searchKeywords: ['inspection', 'clearance', 'defect', 'heat lot', 'certificate', 'lab', 'mtc', 'iso'],
    grantedAuthorizations: [
      GrantedAuthorization(
        description: 'Surface optical defect inspection & rejection mark',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Furnace heat lot chemical metallurgical clearance',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Official plant mill test certificate (MTC) issuance',
        icon: Icons.check_circle,
      ),
    ],
    capabilities: {
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: 'Full Plant',
        isGranted: true,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: 'Lab Tests',
        isGranted: true,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: 'MTC Release',
        isGranted: true,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: 'Locked',
        isGranted: false,
        isLocked: true,
      ),
    },
    auditNote: 'ISO 9001:2015 Scope Enforced',
  ),

  // 4. Commercial & Dispatch
  const SecurityRole(
    id: 'role-dispatch',
    name: 'Commercial & Dispatch',
    department: RoleDepartment.logistics,
    classification: SecurityClassification.high,
    memberCount: 4,
    scopeDescription: 'Logistics & Orders',
    previewTags: ['Sales Hold Release', 'Waybill Print', 'Credit Review'],
    iconData: Icons.local_shipping,
    iconBgColor: Color(0xFFFEF3C7), // bg-amber-100
    iconColor: Color(0xFF92400E), // text-amber-800
    searchKeywords: ['commercial', 'sales', 'waybill', 'credit', 'dispatch', 'customer', 'sap', 'freight'],
    grantedAuthorizations: [
      GrantedAuthorization(
        description: 'Commercial sales order inventory hold release',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Customs & regional freight waybill generation',
        icon: Icons.check_circle,
      ),
      GrantedAuthorization(
        description: 'Tier-2 customer credit limit override review',
        icon: Icons.check_circle,
      ),
    ],
    capabilities: {
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: 'Orders/Inv',
        isGranted: true,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: 'Waybills',
        isGranted: true,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: 'Hold Release',
        isGranted: true,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: 'Locked',
        isGranted: false,
        isLocked: true,
      ),
    },
    auditNote: 'Coupled with SAP Dispatch API',
  ),

  // 5. Super Administrator
  const SecurityRole(
    id: 'role-admin',
    name: 'Super Administrator',
    department: RoleDepartment.governance,
    classification: SecurityClassification.critical,
    memberCount: 2,
    scopeDescription: 'Master Governance',
    previewTags: ['Tenant Schema', 'Audit Trails', 'Role Engine', 'DB Re-Sync'],
    iconData: Icons.admin_panel_settings,
    iconBgColor: Color(0xFF000000), // bg-primary
    iconColor: Color(0xFFFFFFFF), // text-on-primary
    searchKeywords: ['super', 'admin', 'tenant', 'audit', 'role', 'sync', 'security', 'critical', 'root', 'fido2'],
    requiresFido2: true,
    grantedAuthorizations: [
      GrantedAuthorization(
        description: 'Multi-tenant root configuration & replication rules',
        icon: Icons.security,
        isCritical: true,
      ),
      GrantedAuthorization(
        description: 'Immutable audit logs export & forensics retention',
        icon: Icons.security,
        isCritical: true,
      ),
      GrantedAuthorization(
        description: 'System role provisioning & privilege elevation',
        icon: Icons.security,
        isCritical: true,
      ),
      GrantedAuthorization(
        description: 'Direct cold-storage database resynchronization',
        icon: Icons.security,
        isCritical: true,
      ),
    ],
    capabilities: {
      CapabilityType.read: CapabilityScope(
        type: CapabilityType.read,
        label: 'ALL MODULES',
        isGranted: true,
        isCritical: true,
      ),
      CapabilityType.write: CapabilityScope(
        type: CapabilityType.write,
        label: 'RAW CONFIG',
        isGranted: true,
        isCritical: true,
      ),
      CapabilityType.approve: CapabilityScope(
        type: CapabilityType.approve,
        label: 'BYPASS AUTH',
        isGranted: true,
        isCritical: true,
      ),
      CapabilityType.admin: CapabilityScope(
        type: CapabilityType.admin,
        label: 'FULL ROOT',
        isGranted: true,
        isCritical: true,
      ),
    },
    auditNote: 'Requires Hardware FIDO2 2FA',
  ),
];
