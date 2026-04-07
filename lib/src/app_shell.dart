import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_state.dart';
import 'auth/auth_repository.dart';
import 'auth/auth_screen.dart';
import 'bootstrap/app_bootstrap.dart';
import 'data/realtime_session_service.dart';
import 'home_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.appState, required this.bootstrap});

  final AppState appState;
  final AppBootstrapResult bootstrap;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AuthRepository? _authRepository;

  @override
  void initState() {
    super.initState();
    if (widget.bootstrap.isFirebaseConnected) {
      _authRepository = AuthRepository(
        auth: FirebaseAuth.instance,
        firestore: FirebaseFirestore.instance,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.bootstrap.isFirebaseConnected) {
      return HomePage(appState: widget.appState, bootstrap: widget.bootstrap);
    }

    final authRepository = _authRepository;
    if (authRepository == null) {
      return const _CenteredLoader(
        title: 'Preparing authentication',
        subtitle: 'Initializing Firebase services...',
      );
    }

    return StreamBuilder<User?>(
      stream: authRepository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _CenteredLoader(
            title: 'Checking session',
            subtitle: 'Connecting to Firebase Authentication...',
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return AuthScreen(authRepository: authRepository);
        }

        return FutureBuilder<AppUserProfile?>(
          future: authRepository.loadProfile(user.uid),
          builder: (context, profileSnapshot) {
            if (profileSnapshot.connectionState == ConnectionState.waiting) {
              return const _CenteredLoader(
                title: 'Loading profile',
                subtitle: 'Fetching your DriveMate role and profile...',
              );
            }

            final profile = profileSnapshot.data;
            if (profile == null) {
              return _MissingProfileScreen(
                email: user.email ?? '',
                onSignOut: authRepository.signOut,
              );
            }

            return _AuthenticatedHome(
              key: ValueKey(profile.uid),
              appState: widget.appState,
              bootstrap: widget.bootstrap,
              profile: profile,
              onSignOut: authRepository.signOut,
            );
          },
        );
      },
    );
  }
}

class _AuthenticatedHome extends StatefulWidget {
  const _AuthenticatedHome({
    super.key,
    required this.appState,
    required this.bootstrap,
    required this.profile,
    required this.onSignOut,
  });

  final AppState appState;
  final AppBootstrapResult bootstrap;
  final AppUserProfile profile;
  final Future<void> Function() onSignOut;

  @override
  State<_AuthenticatedHome> createState() => _AuthenticatedHomeState();
}

class _AuthenticatedHomeState extends State<_AuthenticatedHome> {
  RealtimeSessionService? _realtimeSessionService;

  @override
  void initState() {
    super.initState();
    _realtimeSessionService = RealtimeSessionService(
      firestore: FirebaseFirestore.instance,
    );
    unawaited(_realtimeSessionService!.start(widget.appState));
  }

  @override
  void dispose() {
    final service = _realtimeSessionService;
    if (service != null) {
      unawaited(service.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HomePage(
      appState: widget.appState,
      bootstrap: widget.bootstrap,
      lockedRole: widget.profile.role == AccountRole.owner
          ? AppRole.owner
          : AppRole.driver,
      sessionLabel:
          '${widget.profile.name.isEmpty ? widget.profile.email : widget.profile.name} / ${widget.profile.role.label}',
      onSignOut: () => unawaited(widget.onSignOut()),
    );
  }
}

class _CenteredLoader extends StatelessWidget {
  const _CenteredLoader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissingProfileScreen extends StatelessWidget {
  const _MissingProfileScreen({required this.email, required this.onSignOut});

  final String email;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(196),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile not found',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'The account $email is authenticated, but it does not have a matching users/{uid} profile document yet.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => unawaited(onSignOut()),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign Out'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
