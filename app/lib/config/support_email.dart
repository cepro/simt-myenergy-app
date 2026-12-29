import '/backend/schema/enums/enums.dart';

/// Where a community's residents can get help. Kept free of app imports so it
/// can be unit tested on the native runner (see AGENTS.md).
String supportEmailFor(EscoCodeEnum esco) {
  switch (esco) {
    case EscoCodeEnum.wlce:
      return 'hello@waterlilies.energy';
    case EscoCodeEnum.hmce:
      return 'hello@hazelmead.energy';
    case EscoCodeEnum.unknown:
      // fallback: the web address matches no community we know (or we are not
      // on the web), so there is no community mailbox to give
      return 'hello@simtricity.ai';
  }
}

/// Shown on the Register tab when an account could not be created.
String registrationFailureMessageFor(EscoCodeEnum esco) =>
    'Registration failure, try again or contact support at '
    '${supportEmailFor(esco)}.\n\n'
    'NOTE: if you received an invite by email you must use that email on '
    'register.';
