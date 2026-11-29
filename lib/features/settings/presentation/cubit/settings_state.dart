import 'package:equatable/equatable.dart';

import '../../domain/entities/app_settings.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.settings,
    this.isSyncing = false,
    this.isCloudSynced = false,
    this.lastSyncedUtc,
    this.cachedEntryCount = 0,
    this.statusMessage,
  });

  final AppSettings settings;
  final bool isSyncing;
  final bool isCloudSynced;
  final DateTime? lastSyncedUtc;
  final int cachedEntryCount;
  final String? statusMessage;

  SettingsState copyWith({
    AppSettings? settings,
    bool? isSyncing,
    bool? isCloudSynced,
    DateTime? lastSyncedUtc,
    int? cachedEntryCount,
    String? statusMessage,
    bool clearStatusMessage = false,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      isSyncing: isSyncing ?? this.isSyncing,
      isCloudSynced: isCloudSynced ?? this.isCloudSynced,
      lastSyncedUtc: lastSyncedUtc ?? this.lastSyncedUtc,
      cachedEntryCount: cachedEntryCount ?? this.cachedEntryCount,
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  List<Object?> get props => [
    settings,
    isSyncing,
    isCloudSynced,
    lastSyncedUtc,
    cachedEntryCount,
    statusMessage,
  ];
}
