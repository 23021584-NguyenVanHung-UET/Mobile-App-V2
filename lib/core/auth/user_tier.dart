import 'package:flutter_riverpod/flutter_riverpod.dart';

/// User access tier as defined in v2platform_design.md §3.
///
/// Tier is per-user, not per-org. Admin of org assigns tier
/// within limits V2Secure grants to the org.
enum UserTier {
  /// T1 — Viewer: overview only, color-coded health, no technical details.
  t1,

  /// T2 — Analyst: alert feed, ack, escalate, log, report.
  t2,

  /// T3 — Engineer: full access, SSH, raw data, AI assistant.
  t3,
}

/// Human-readable display name for UI badges / chips.
extension UserTierLabel on UserTier {
  String get label => switch (this) {
        UserTier.t1 => 'Viewer',
        UserTier.t2 => 'Analyst',
        UserTier.t3 => 'Engineer',
      };

  String get code => switch (this) {
        UserTier.t1 => 'T1',
        UserTier.t2 => 'T2',
        UserTier.t3 => 'T3',
      };

  /// Whether this tier can see technical details (alert feed, raw metrics).
  bool get isTechnical => this == UserTier.t2 || this == UserTier.t3;

  /// Whether this tier has full control (SSH, config, AI assistant).
  bool get isEngineer => this == UserTier.t3;
}

/// Current user tier — sourced from JWT `tier` claim after login.
///
/// Default is T3 during development so all features are visible.
/// After API integration, this will be set from the decoded JWT.
final tierProvider = StateProvider<UserTier>((ref) => UserTier.t3);
