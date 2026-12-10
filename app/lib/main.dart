import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'auth/supabase_auth/supabase_user_provider.dart';
import 'auth/supabase_auth/auth_util.dart';

import '/backend/supabase/supabase.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import 'flutter_flow/flutter_flow_util.dart';
import 'package:floating_bottom_navigation_bar/floating_bottom_navigation_bar.dart';
import 'config/environment.dart';
import 'config/running_build.dart';
import '/custom_code/actions/index.dart' as actions;
import '/actions/actions.dart' as action_blocks;
import 'index.dart';

import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode;

// Release version passed at build time via --dart-define
const String appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'unknown');

const String _sentryDsn =
    'https://b378c6db98e5c54511fc29154355f563@o4506409083994112.ingest.sentry.io/4506409085042688';

// Only report to Sentry from live deploy builds: bin/build-fly builds with
// ENV=prod in release mode and always sets APP_VERSION. Local runs, dev
// builds and ad-hoc test builds send nothing (an empty DSN disables the SDK;
// the app still runs normally).
bool get _sentryEnabled =>
    kReleaseMode && Environment.config.env == 'prod' && appVersion != 'unknown';

void main() async {
  Environment.initialize();
  publishRunningBuild(appVersion);

  await SentryFlutter.init((options) {
    options.dsn = _sentryEnabled ? _sentryDsn : '';
    options.environment = 'production';
    // Set tracesSampleRate to 1.0 to capture 100% of transactions for performance monitoring.
    // We recommend adjusting this value in production.
    options.tracesSampleRate = 1.0;
    // Set release version for sourcemap matching (passed at build time)
    options.release = appVersion;
  }, appRunner: () async {
    WidgetsFlutterBinding.ensureInitialized();
    GoRouter.optionURLReflectsImperativeAPIs = true;
    usePathUrlStrategy();
  
    // Set the ErrorWidget's builder before the app is started.
    // From: https://api.flutter.dev/flutter/widgets/ErrorWidget-class.html
    ErrorWidget.builder = (FlutterErrorDetails details) {
      print('Error occurred: ${details.exception}');
      print('Stack trace: ${details.stack}');
  
      // If we're in debug mode, use the normal error widget which shows the error
      // message:
      if (kDebugMode) {
        return ErrorWidget(details.exception);
      }
      // In release builds, show a yellow-on-blue message instead:
      return ReleaseModeErrorWidget(details: details);
    };
  
    await SupaFlow.initialize();
  
    await FlutterFlowTheme.initialize();
  
    final appState = FFAppState(); // Initialize FFAppState
    await appState.initializePersistedState();
  
    // Start final custom actions code
    await actions.initSseEventsSubscription();
    // End final custom actions code
  
    runApp(ChangeNotifierProvider(
      create: (context) => appState,
      child: const MyApp(),
    ));
  });
}

class ReleaseModeErrorWidget extends StatelessWidget {
  const ReleaseModeErrorWidget({super.key, required this.details});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Error!\n${details.exception}',
          style: const TextStyle(color: Colors.black, fontSize: 18.0),
          textAlign: TextAlign.center),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  State<MyApp> createState() => _MyAppState();

  static _MyAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>()!;
}

class MyAppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
      };
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = FlutterFlowTheme.themeMode;

  late AppStateNotifier _appStateNotifier;
  late GoRouter _router;
  String getRoute([RouteMatchBase? routeMatch]) {
    final RouteMatchBase lastMatch =
        routeMatch ?? _router.routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : _router.routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }

  List<String> getRouteStack() =>
      _router.routerDelegate.currentConfiguration.matches
          .map((e) => getRoute(e))
          .toList();
  late Stream<BaseAuthUser> userStream;

  @override
  void initState() {
    super.initState();

    _appStateNotifier = AppStateNotifier.instance;
    _router = createRouter(_appStateNotifier);
    FFAppState().onImpersonationExpired = () {
      _resetAfterImpersonationExpiry = true;
      _maybeResetAfterImpersonationExpiry();
    };
    userStream = myEnergySupabaseUserStream()
      ..listen((user) {
        _appStateNotifier.update(user);
        _maybeResetAfterImpersonationExpiry();
        // Only stop showing splash image after we have user state
        if (!_appStateNotifier.showSplashImage) {
          // Splash image already stopped
        } else {
          _appStateNotifier.stopShowingSplashImage();
        }
      });
    jwtTokenStream.listen((_) {});
  }

  // Set when an expired impersonation token was dropped. The app state
  // still holds the impersonated customer's data, so once we have a
  // logged-in user and a navigator, run the normal stop-impersonation
  // flow to reload the real user's details.
  bool _resetAfterImpersonationExpiry = false;

  void _maybeResetAfterImpersonationExpiry() {
    if (!_resetAfterImpersonationExpiry || !_appStateNotifier.loggedIn) {
      return;
    }
    _resetAfterImpersonationExpiry = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = appNavigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;
      action_blocks.stopImpersonation(ctx);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void setThemeMode(ThemeMode mode) => safeSetState(() {
        _themeMode = mode;
        FlutterFlowTheme.saveThemeMode(mode);
      });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appStateNotifier,
      builder: (context, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'MyEnergy',
          scrollBehavior: MyAppScrollBehavior(),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en', '')],
          theme: ThemeData(
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
          ),
          themeMode: _themeMode,
          routerConfig: _router,
        );
      },
    );
  }
}

class NavBarPage extends StatefulWidget {
  const NavBarPage({
    super.key,
    this.initialPage,
    this.page,
    this.disableResizeToAvoidBottomInset = false,
  });

  final String? initialPage;
  final Widget? page;
  final bool disableResizeToAvoidBottomInset;

  @override
  _NavBarPageState createState() => _NavBarPageState();
}

/// This is the private State class that goes with NavBarPage.
class _NavBarPageState extends State<NavBarPage> {
  String _currentPageName = 'HomePage';
  late Widget? _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPageName = widget.initialPage ?? _currentPageName;
    _currentPage = widget.page;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = {
      'HomePage': const HomePageWidget(),
      'MyEnergyPage': const MyEnergyPageWidget(),
      'PaymentsPage': const PaymentsPageWidget(),
    };
    final currentIndex = tabs.keys.toList().indexOf(_currentPageName);

    final MediaQueryData queryData = MediaQuery.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: !widget.disableResizeToAvoidBottomInset,
      body: MediaQuery(
          data: queryData
              .removeViewInsets(removeBottom: true)
              .removeViewPadding(removeBottom: true),
          child: _currentPage ?? tabs[_currentPageName]!),
      extendBody: true,
      bottomNavigationBar: Visibility(
        visible: responsiveVisibility(
          context: context,
          tabletLandscape: false,
          desktop: false,
        ),
        child: FloatingNavbar(
          currentIndex: currentIndex,
          onTap: (i) => safeSetState(() {
            _currentPage = null;
            _currentPageName = tabs.keys.toList()[i];
          }),
          backgroundColor: Colors.white,
          selectedItemColor: FlutterFlowTheme.of(context).alternate,
          unselectedItemColor: FlutterFlowTheme.of(context).secondaryText,
          selectedBackgroundColor: const Color(0x00000000),
          borderRadius: 8.0,
          itemBorderRadius: 8.0,
          margin: const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
          padding: const EdgeInsetsDirectional.fromSTEB(0.0, 0.0, 0.0, 0.0),
          width: double.infinity,
          elevation: 0.0,
          items: [
            FloatingNavbarItem(
              customWidget: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.home_outlined,
                    color: currentIndex == 0
                        ? FlutterFlowTheme.of(context).alternate
                        : FlutterFlowTheme.of(context).secondaryText,
                    size: 24.0,
                  ),
                  Text(
                    'Home',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: currentIndex == 0
                          ? FlutterFlowTheme.of(context).alternate
                          : FlutterFlowTheme.of(context).secondaryText,
                      fontSize: 11.0,
                    ),
                  ),
                ],
              ),
            ),
            FloatingNavbarItem(
              customWidget: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.electrical_services,
                    color: currentIndex == 1
                        ? FlutterFlowTheme.of(context).alternate
                        : FlutterFlowTheme.of(context).secondaryText,
                    size: 24.0,
                  ),
                  Text(
                    'My Energy',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: currentIndex == 1
                          ? FlutterFlowTheme.of(context).alternate
                          : FlutterFlowTheme.of(context).secondaryText,
                      fontSize: 11.0,
                    ),
                  ),
                ],
              ),
            ),
            FloatingNavbarItem(
              customWidget: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.credit_card_rounded,
                    color: currentIndex == 2
                        ? FlutterFlowTheme.of(context).alternate
                        : FlutterFlowTheme.of(context).secondaryText,
                    size: 24.0,
                  ),
                  Text(
                    'Payments',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: currentIndex == 2
                          ? FlutterFlowTheme.of(context).alternate
                          : FlutterFlowTheme.of(context).secondaryText,
                      fontSize: 11.0,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
