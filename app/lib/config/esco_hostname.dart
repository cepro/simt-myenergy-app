import '/backend/schema/enums/enums.dart';

/// Which community a hostname belongs to.
///
/// Deployed sites are `<anything>.<community>.energy`; a local run is
/// `<community>.localhost` (see bin/run-local). Kept free of app imports so
/// it can be unit tested on the native runner (see AGENTS.md).
EscoCodeEnum escoCodeFromHostname(String? hostname) {
  if (hostname == null) return EscoCodeEnum.unknown;

  if (hostname.endsWith('.waterlilies.energy') ||
      hostname == 'waterlilies.localhost') {
    return EscoCodeEnum.wlce;
  }

  if (hostname.endsWith('.hazelmead.energy') ||
      hostname == 'hazelmead.localhost') {
    return EscoCodeEnum.hmce;
  }

  // fallback: a server bound to all interfaces has no community name, so
  // treat it as wlce
  if (hostname == '0.0.0.0') {
    return EscoCodeEnum.wlce;
  }

  return EscoCodeEnum.unknown;
}
