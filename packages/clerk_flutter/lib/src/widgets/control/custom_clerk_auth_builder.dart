import 'dart:developer' as developer;
import 'package:clerk_auth/clerk_auth.dart' as clerk;
import 'package:clerk_flutter/clerk_flutter.dart';
import 'package:flutter/material.dart';

/// A hydration-safe replacement for [ClerkAuthBuilder].
///
/// Guarantees no flicker and no premature signedOutBuilder calls by waiting
/// until [HydratedClerkAuthState.initialize] completes.
class CustomClerkAuthBuilder extends StatefulWidget {
  const CustomClerkAuthBuilder({
    super.key,
    required this.loadingBuilder,
    required this.signedInBuilder,
    required this.signedOutBuilder,
  });

  final WidgetBuilder loadingBuilder;
  final AuthWidgetBuilder signedInBuilder;
  final AuthWidgetBuilder signedOutBuilder;

  @override
  State<CustomClerkAuthBuilder> createState() =>
      _CustomClerkAuthBuilderState();
}

class _CustomClerkAuthBuilderState extends State<CustomClerkAuthBuilder> {
  ClerkAuthState? _auth;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _auth = ClerkAuth.of(context, listen: false);
  }

  @override
  void dispose() {
    super.dispose();
  }

  bool _isHydrated(ClerkAuthState auth) {
    if (auth is HydratedClerkAuthState) {
      return auth.isHydrated;
    }
    // If not using hydrated state, treat as already hydrated
    return true;
  }

  @override
  Widget build(BuildContext context) {
    developer.log('is auth null: ${_auth == null}', name: 'CustomClerkAuthBuilder');
    final ClerkAuthState auth = _auth ?? ClerkAuth.of(context, listen: false);

    return ListenableBuilder(
      listenable: auth,
      builder: (BuildContext context, Widget? _) {
        final bool hydrated = _isHydrated(auth);
        developer.log('hydration_status: $hydrated', name: 'CustomClerkAuthBuilder');
        if (hydrated == false) {
          developer.log('showing_loading_builder', name: 'CustomClerkAuthBuilder');
          return widget.loadingBuilder(context);
        }
        final clerk.User? user = auth.client.user;
        final bool isSignedIn = user != null;
        developer.log('user_present: $isSignedIn', name: 'CustomClerkAuthBuilder');
        developer.log(
          isSignedIn ? 'render_signed_in_builder' : 'render_signed_out_builder',
          name: 'CustomClerkAuthBuilder',
        );
        return isSignedIn
            ? widget.signedInBuilder(context, auth)
            : widget.signedOutBuilder(context, auth);
      },
    );
  }
}

