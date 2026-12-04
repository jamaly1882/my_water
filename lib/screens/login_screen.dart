
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/app_bootstrap.dart';
import '../services/sign_in_result.dart';
import '../widgets/my_app_bar.dart';

// تحميل مؤجل للشاشات الثقيلة
import '../home_screen.dart' deferred as home_screen;
import '../services/sign_in_flow.dart' deferred as sign_in_flow;
import 'set_up_mshrf/setup_mshrf_screen.dart' deferred as setup_mshrf;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  FirebaseAuth get auth => FirebaseAuth.instance;

  static const String platformName =
      'AZAL Water Management Platform';

  Timer? _prefetchTimer;

  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  bool loading = false;
  bool obscurePassword = true;

  String stage = '';

  // بيانات الحساب التجريبي
  static const String demoUsername = 'demo';
  static const String demoPassword = 'Demo@123456';
  static const String demoEmail = 'demo@mywater.com';

  @override
  void initState() {
    super.initState();

    AppBootstrap.start();

    AppBootstrap.state.addListener(_onBootstrapChanged);

    if (AppBootstrap.isReady) {
      schedulePrefetch();
    }
  }

  void _onBootstrapChanged() {
    if (AppBootstrap.isReady) {
      schedulePrefetch();
    }
  }

  // تحميل الشاشات في الخلفية
  void schedulePrefetch() {
    _prefetchTimer?.cancel();

    _prefetchTimer = Timer(
      const Duration(seconds: 5),
      () {
        if (!mounted || !AppBootstrap.isReady) return;

        home_screen.loadLibrary().catchError((_) {});
        setup_mshrf.loadLibrary().catchError((_) {});
        sign_in_flow.loadLibrary().catchError((_) {});
      },
    );
  }

  // تحويل اسم المستخدم إلى بريد Firebase
  String createEmail(String username) {
    final value = username.trim();

    if (value.contains('@')) {
      return value.toLowerCase();
    }

    return '$value@mywater.com';
  }

  // تسجيل الدخول
  Future<void> login({bool demo = false}) async {
    if (loading) return;

    if (!AppBootstrap.isReady) {
      AppBootstrap.ensureStarted();

      message(
        AppBootstrap.lastHint ??
            'Preparing the connection… try again in a moment',
      );

      return;
    }

    final username = demo
        ? demoUsername
        : usernameController.text.trim();

    final password = demo
        ? demoPassword
        : passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      message('Enter your username and password');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final String email = demo
          ? demoEmail
          : createEmail(username);

      final UserCredential credential =
          await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? user = credential.user;

      if (user == null) {
        message('Could not load user data');
        return;
      }

      await showLoading('Checking your account…');

      await sign_in_flow.loadLibrary();

      if (!mounted) return;

      final SignInResult signIn =
          await sign_in_flow.resolveProfile(
        uid: user.uid,
        email: user.email,
        demo: demo,
        requireLocation: true,
      );

      if (!mounted) return;

      switch (signIn.outcome) {
        case SignInOutcome.admin:
          await openAdminScreens();
          return;

        case SignInOutcome.supervisor:
          await openSupervisorHome(signIn.profile);
          return;

        case SignInOutcome.userNotFound:
          await failSignIn('User record not found');
          return;

        case SignInOutcome.inactive:
          await failSignIn('This account is not activated');
          return;

        case SignInOutcome.notSupervisor:
          await failSignIn(
            'You do not have access permission',
          );
          return;

        case SignInOutcome.notDemo:
          await failSignIn('This is not a demo account');
          return;

        case SignInOutcome.incompleteLocation:
          await failSignIn(
            'Supervisor location data is incomplete',
          );
          return;

        case SignInOutcome.error:
          await failSignIn(
            signIn.message.isEmpty
                ? 'Could not verify your sign-in'
                : 'Could not verify your sign-in: ${signIn.message}',
          );
          return;
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage;

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'User not found';
          break;

        case 'wrong-password':
          errorMessage = 'Wrong password';
          break;

        case 'invalid-email':
          errorMessage = 'Invalid email address';
          break;

        case 'invalid-credential':
          errorMessage = 'Wrong username or password';
          break;

        case 'user-disabled':
          errorMessage = 'This account is disabled';
          break;

        case 'too-many-requests':
          errorMessage = 'Too many attempts — try again later';
          break;

        case 'network-request-failed':
          errorMessage = 'Check your internet connection';
          break;

        default:
          errorMessage = e.message ?? 'Sign-in error';
      }

      message(errorMessage);
    } catch (e) {
      message('Something went wrong while signing in');
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
          stage = '';
        });
      }
    }
  }

  // فتح الصفحة الرئيسية للمشرف
  Future<void> openSupervisorHome(
    SupervisorProfile? profile,
  ) async {
    if (profile == null) {
      await failSignIn('Could not verify your sign-in');
      return;
    }

    await showLoading('Loading the dashboard…');

    await home_screen.loadLibrary();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => home_screen.HomeScreen(
          isAdmin: false,
          supervisorId: profile.uid,
          provinceId: profile.provinceId,
          provinceName: profile.provinceName,
          districtId: profile.districtId,
          districtName: profile.districtName,
          hamletId: profile.hamletId,
          hamletName: profile.hamletName,
          villageId: profile.villageId,
          villageName: profile.villageName,
          wellId: profile.wellId,
          wellName: profile.wellName,
        ),
      ),
    );
  }

  // الخروج عند فشل التحقق
  Future<void> failSignIn(String text) async {
    try {
      await auth.signOut();
    } catch (_) {}

    if (!mounted) return;

    message(text);
  }

  Future<void> showLoading(String text) async {
    if (!mounted) return;

    setState(() {
      stage = text;
    });
  }

  // فتح شاشات المدير
  Future<void> openAdminScreens() async {
    await showLoading('Loading the admin screens…');

    await setup_mshrf.loadLibrary();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => setup_mshrf.SetupMshrfScreen(),
      ),
    );
  }

  // الحساب التجريبي
  Future<void> loginDemo() async {
    if (loading) return;

    await login(demo: true);
  }

  // الرسائل
  void message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          textAlign: TextAlign.right,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _prefetchTimer?.cancel();

    AppBootstrap.state.removeListener(
      _onBootstrapChanged,
    );

    usernameController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  // واجهة تسجيل الدخول
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF5F9FF),

        appBar: const MyAppBar(
          title: 'Sign In',
          icon: Icons.login,
        ),

        body: SafeArea(
          child: ValueListenableBuilder<BootstrapState>(
            valueListenable: AppBootstrap.state,
            builder: (context, bootState, _) {
              final bool ready =
                  bootState == BootstrapState.ready;

              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 500,
                    ),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // حالة الاتصال
                            if (!ready) ...[
                              _BootstrapNotice(
                                state: bootState,
                              ),
                              const SizedBox(height: 18),
                            ],

                            // أيقونة المياه
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.water_drop,
                                size: 60,
                                color: Colors.blue.shade700,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // اسم المنصة
                            const Text(
                              platformName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: Color(0xff1565C0),
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Sign in to continue',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            const SizedBox(height: 25),

                            // اسم المستخدم
                            TextField(
                              controller: usernameController,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: 'Username or email',
                                hintText:
                                    'Supervisor ID or manager email',
                                prefixIcon: const Icon(
                                  Icons.person,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // كلمة المرور
                            TextField(
                              controller: passwordController,
                              obscureText: obscurePassword,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                if (!loading) {
                                  login();
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(
                                  Icons.lock,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: loading
                                      ? null
                                      : () {
                                          setState(() {
                                            obscurePassword =
                                                !obscurePassword;
                                          });
                                        },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility
                                        : Icons.visibility_off,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(10),
                                ),
                              ),
                            ),

                            const SizedBox(height: 25),

                            // تسجيل الدخول
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: (loading || !ready)
                                    ? null
                                    : () => login(),
                                icon: loading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child:
                                            CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.login),
                                label: Text(
                                  loading
                                      ? (stage.isEmpty
                                          ? 'Signing in…'
                                          : stage)
                                      : 'Sign in',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // الحساب التجريبي
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: (loading || !ready)
                                    ? null
                                    : loginDemo,
                                icon: const Icon(
                                  Icons.verified_user,
                                  color: Colors.green,
                                ),
                                label: const Text(
                                  'Continue with the demo account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Colors.green,
                                    width: 1.5,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              'A demo account for evaluating the system',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),

                            const SizedBox(height: 18),

                            // اسم المنصة أسفل البطاقة
                            Text(
                              platformName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ============================================================
// شريط حالة تهيئة Firebase
// ============================================================

class _BootstrapNotice extends StatelessWidget {
  const _BootstrapNotice({
    required this.state,
  });

  final BootstrapState state;

  @override
  Widget build(BuildContext context) {
    if (state == BootstrapState.failed) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4E5),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: const Color(0xFFFFB74D),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'تعذّر الاتصال بخدمات Firebase',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B3D00),
              ),
            ),

            const SizedBox(height: 2),

            const Text(
              'Could not reach Firebase',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF8A5A12),
              ),
            ),

            if (AppBootstrap.lastHint != null) ...[
              const SizedBox(height: 8),
              Text(
                AppBootstrap.lastHint!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: Color(0xFF6B3D00),
                ),
              ),
            ],

            if (AppBootstrap.lastError != null) ...[
              const SizedBox(height: 6),
              Text(
                AppBootstrap.lastError!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: Color(0xFF8A5A12),
                ),
              ),
            ],

            if (AppBootstrap.sdkState != null) ...[
              const SizedBox(height: 4),
              Text(
                'SDK: ${AppBootstrap.sdkState}',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontFamily: 'monospace',
                  color: Color(0xFF8A5A12),
                ),
              ),
            ],

            const SizedBox(height: 10),

            SizedBox(
              height: 38,
              child: FilledButton.icon(
                onPressed: () {
                  AppBootstrap.retry();
                },
                icon: const Icon(
                  Icons.refresh,
                  size: 18,
                ),
                label: const Text(
                  'إعادة المحاولة',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ),

            if (AppBootstrap.canHardReload) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                child: OutlinedButton.icon(
                  onPressed: () {
                    if (!AppBootstrap.hardReload()) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'تم استخدام التنظيف مرة واحدة بالفعل — '
                            'أغلق التبويب وافتحه من جديد.',
                            textAlign: TextAlign.right,
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.cleaning_services_outlined,
                    size: 18,
                  ),
                  label: const Text(
                    'مسح الكاش وإعادة التحميل',
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final bool retrying = AppBootstrap.attempt > 1;

    return Column(
      children: [
        const LinearProgressIndicator(
          minHeight: 3,
        ),
        const SizedBox(height: 8),
        Text(
          retrying
              ? 'جارٍ إعادة المحاولة (${AppBootstrap.attempt} من '
                  '${AppBootstrap.maxAttempts})… يمكنك كتابة بياناتك الآن'
              : 'جارٍ تجهيز الاتصال… يمكنك كتابة بياناتك الآن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
