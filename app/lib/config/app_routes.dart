/// Central navigation entry-point constants.
///
/// `appInitialRoute` is the authenticated landing destination: where a
/// successful login/registration (and any generic "back to the app" flow)
/// navigates. The platform's navigation wiring rewrites this value to the
/// app's first visible tab route once the real feature navigation exists, so
/// auth screens must navigate with `context.go(appInitialRoute)` — never a
/// hardcoded '/'.
const String appInitialRoute = '/';
