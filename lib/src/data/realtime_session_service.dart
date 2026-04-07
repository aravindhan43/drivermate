import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../app_state.dart';

class RealtimeSessionService {
  RealtimeSessionService({
    required FirebaseFirestore firestore,
    this.collectionPath = 'live_sessions',
    this.sessionId = 'shared_demo',
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;
  final String collectionPath;
  final String sessionId;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;
  AppState? _appState;
  VoidCallback? _localListener;
  String? _lastSyncedPayload;
  bool _isApplyingRemoteState = false;

  DocumentReference<Map<String, dynamic>> get _documentRef =>
      _firestore.collection(collectionPath).doc(sessionId);

  String get sessionPath => '$collectionPath/$sessionId';

  Future<void> start(AppState appState) async {
    _appState ??= appState;
    _localListener ??= _pushLocalState;
    appState.addListener(_localListener!);

    _subscription = _documentRef.snapshots().listen(
      (snapshot) => unawaited(_handleSnapshot(snapshot)),
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('Firestore realtime session stream error: $error');
      },
    );

    try {
      final existingSnapshot = await _documentRef.get();
      if (!existingSnapshot.exists) {
        await _writeState(appState.toMap());
      }
    } on Object catch (error) {
      debugPrint('Firestore realtime session bootstrap failed: $error');
    }
  }

  Future<void> dispose() async {
    if (_appState != null && _localListener != null) {
      _appState!.removeListener(_localListener!);
    }
    await _subscription?.cancel();
  }

  Future<void> _handleSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final appState = _appState;
    if (appState == null) {
      return;
    }

    if (!snapshot.exists) {
      await _writeState(appState.toMap());
      return;
    }

    final snapshotData = snapshot.data();
    if (snapshotData == null) {
      return;
    }

    final rawState = snapshotData['state'];
    if (rawState is! Map) {
      return;
    }

    final stateMap = Map<String, dynamic>.from(rawState);
    final payload = _canonicalPayloadFor(stateMap);
    if (payload == _lastSyncedPayload) {
      return;
    }

    try {
      final nextState = AppState.fromMap(stateMap);
      _lastSyncedPayload = payload;
      _isApplyingRemoteState = true;
      appState.replaceWith(nextState);
    } on Object catch (error) {
      debugPrint('Failed to parse Firestore realtime session: $error');
    } finally {
      _isApplyingRemoteState = false;
    }
  }

  void _pushLocalState() {
    final appState = _appState;
    if (appState == null || _isApplyingRemoteState) {
      return;
    }

    final stateMap = appState.toMap();
    final payload = _canonicalPayloadFor(stateMap);
    if (payload == _lastSyncedPayload) {
      return;
    }

    _lastSyncedPayload = payload;
    unawaited(_writeState(stateMap));
  }

  Future<void> _writeState(Map<String, dynamic> stateMap) async {
    try {
      await _documentRef.set({
        'schemaVersion': 1,
        'updatedAt': FieldValue.serverTimestamp(),
        'state': stateMap,
      }, SetOptions(merge: true));
    } on Object catch (error) {
      debugPrint('Failed to write Firestore realtime session: $error');
    }
  }

  String _canonicalPayloadFor(Map<String, dynamic> value) {
    Object normalize(Object? input) {
      if (input is Map) {
        final entries = input.entries.toList()
          ..sort(
            (left, right) =>
                left.key.toString().compareTo(right.key.toString()),
          );
        return {
          for (final entry in entries)
            entry.key.toString(): normalize(entry.value),
        };
      }
      if (input is List) {
        return input.map(normalize).toList();
      }
      return input ?? '';
    }

    return jsonEncode(normalize(value));
  }
}
