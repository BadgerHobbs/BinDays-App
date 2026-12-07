// External Imports
import 'dart:convert';
import 'package:bindays_client/models/address.dart';
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/collector.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Internal Imports
import 'package:bindays_app/data/models/bin_collection_notification.dart';
import 'package:bindays_app/data/models/saved_location.dart';
import 'package:bindays_app/client/bindays_client.dart';
import 'package:bindays_app/misc/migrate_legacy.dart';

/// Manages shared preferences.
class SharedPreferencesManager {
  static SharedPreferences? _sharedPreferences;

  static const _collectorKey = 'cachedCollector';
  static const _addressKey = 'cachedAddress';
  static const _binDaysKey = 'cachedBinDays';
  static const _locationsKey = 'cachedLocations';
  static const _selectedLocationIdKey = 'cachedSelectedLocationId';
  static const _notificationsKey = 'cachedNotifications';
  static const _lastRefreshKey = 'cachedLastRefresh';
  static const _isDarkModeKey = 'cachedIsDarkMode';
  static const _requestReviewAfterKey = 'requestReviewAfter';
  static const _showBinTypeIconsKey = 'showBinTypeIcons';
  static const _groupByBinKey = 'groupByBin';
  static const _noticeFirstSeenKey = 'noticeFirstSeen';
  static const _dismissedNoticesKey = 'dismissedNotices';

  static Future<void> loadSharedPreferences() async {
    if (_sharedPreferences != null) return;
    _sharedPreferences = await SharedPreferences.getInstance();

    // Try to migrate legacy data.
    // This is done in a try finally block so that if there is an error
    // during migration, the app will still load.
    try {
      await _migrateLegacyData();
    } finally {}
  }

  /// Clears the cached [SharedPreferences] instance so the next
  /// [loadSharedPreferences] call re-reads (and re-migrates) the store.
  @visibleForTesting
  static void resetForTesting() {
    _sharedPreferences = null;
  }

  /// Migrate data from legacy 1.x version
  static Future<void> _migrateLegacyData() async {
    // Migrate dark mode if it is not already set.
    if (_sharedPreferences?.getBool(_isDarkModeKey) == null) {
      final darkMode = MigrateLegacy.migrateDarkMode(_sharedPreferences!);
      if (darkMode != null) {
        await setIsDarkMode(darkMode);
      }
    }

    // Migrate notifications if it is not already set.
    if (getSharedPreferenceJson(_notificationsKey) == null) {
      final notifications = MigrateLegacy.migrateNotifications(
        _sharedPreferences!,
      );
      if (notifications != null) {
        await setNotifications(notifications);
      }
    }

    // Migrate address if it is not already set.
    // Collector will already be set if the address is.
    if (getSharedPreferenceJson(_addressKey) == null) {
      final address = MigrateLegacy.migrateAddress(_sharedPreferences!);
      if (address != null) {
        final collector = await binDaysClient.getCollector(address.postcode!);
        await setCollector(collector);
        await setAddress(address);
      }
    }

    // Migrate the single-address (2.x) data into the multi-address locations
    // list. Only wrap when both a collector and address are present so a
    // partially-migrated 1.x install (e.g. an offline collector lookup) does
    // not create a broken location.
    if (getSharedPreferenceJson(_locationsKey) == null) {
      final collector = getCollector();
      final address = getAddress();
      if (collector != null && address != null) {
        final location = SavedLocation(
          collector: collector,
          address: address,
          binDays: getBinDays(),
          lastRefresh: getLastRefresh(),
        );
        await setLocations([location]);
        await setSelectedLocationId(location.id);
      }
    }
  }

  /// Generic method to get and parse shared preferences json
  static dynamic getSharedPreferenceJson(String key) {
    final json = _sharedPreferences?.getString(key);
    if (json == null) return null;
    return jsonDecode(json);
  }

  /// Set shared preferences json.
  static Future<void> setSharedPreferenceJson(String key, String json) async {
    await _sharedPreferences?.setString(key, json);
  }

  /// Get collector from shared preferences json.
  static Collector? getCollector() {
    final collectorJson = getSharedPreferenceJson(_collectorKey);
    if (collectorJson == null) return null;
    return Collector.fromJson(collectorJson);
  }

  /// Set collector shared preferences json.
  static Future<void> setCollector(Collector collector) async {
    final collectorJson = collector.toJson();
    await setSharedPreferenceJson(_collectorKey, jsonEncode(collectorJson));
  }

  /// Get address from shared preferences json.
  static Address? getAddress() {
    final addressJson = getSharedPreferenceJson(_addressKey);
    if (addressJson == null) return null;
    return Address.fromJson(addressJson);
  }

  /// Set address shared preferences json.
  static Future<void> setAddress(Address address) async {
    final addressJson = address.toJson();
    await setSharedPreferenceJson(_addressKey, jsonEncode(addressJson));
  }

  /// Get bin days from shared preferences json.
  static List<BinDay>? getBinDays() {
    final binDaysJson = getSharedPreferenceJson(_binDaysKey);
    if (binDaysJson == null) return null;

    List<BinDay> binDays = [];
    for (var binDayJson in binDaysJson) {
      binDays.add(BinDay.fromJson(binDayJson));
    }
    return binDays;
  }

  /// Set bin days shared preferences json.
  static Future<void> setBinDays(List<BinDay> binDays) async {
    final binDaysJson = binDays.map((binDay) => binDay.toJson()).toList();
    await setSharedPreferenceJson(_binDaysKey, jsonEncode(binDaysJson));
  }

  /// Get saved locations from shared preferences json.
  static List<SavedLocation>? getLocations() {
    final locationsJson = getSharedPreferenceJson(_locationsKey);
    if (locationsJson == null) return null;

    return (locationsJson as List)
        .map((locationJson) => SavedLocation.fromJson(locationJson))
        .toList();
  }

  /// Set saved locations shared preferences json.
  static Future<void> setLocations(List<SavedLocation> locations) async {
    final locationsJson =
        locations.map((location) => location.toJson()).toList();
    await setSharedPreferenceJson(_locationsKey, jsonEncode(locationsJson));
  }

  /// Get the selected location id from shared preferences.
  static String? getSelectedLocationId() {
    return _sharedPreferences?.getString(_selectedLocationIdKey);
  }

  /// Set the selected location id in shared preferences.
  static Future<void> setSelectedLocationId(String? id) async {
    if (id == null) {
      await _sharedPreferences?.remove(_selectedLocationIdKey);
    } else {
      await _sharedPreferences?.setString(_selectedLocationIdKey, id);
    }
  }

  /// Get notifications from shared preferences json.
  static List<BinCollectionNotification>? getNotifications() {
    final notificationsJson = getSharedPreferenceJson(_notificationsKey);
    if (notificationsJson == null) return null;

    List<BinCollectionNotification> notifications = [];
    for (var notificationJson in notificationsJson) {
      notifications.add(BinCollectionNotification.fromJson(notificationJson));
    }
    return notifications;
  }

  /// Set notifications shared preferences json.
  static Future<void> setNotifications(
    List<BinCollectionNotification> notifications,
  ) async {
    final notificationsJson =
        notifications.map((notification) => notification.toJson()).toList();
    await setSharedPreferenceJson(
      _notificationsKey,
      jsonEncode(notificationsJson),
    );
  }

  /// Get last refresh from shared preferences json.
  static DateTime? getLastRefresh() {
    final lastRefreshString = _sharedPreferences?.getString(_lastRefreshKey);
    if (lastRefreshString == null) return null;
    return DateTime.parse(lastRefreshString);
  }

  /// Set last refresh shared preferences json.
  static Future<void> setLastRefresh(DateTime lastRefresh) async {
    await _sharedPreferences?.setString(
      _lastRefreshKey,
      lastRefresh.toIso8601String(),
    );
  }

  /// Get is dark mode from shared preferences json.
  static bool getIsDarkMode() {
    return _sharedPreferences?.getBool(_isDarkModeKey) ?? false;
  }

  /// Set is dark mode shared preferences json.
  static Future<void> setIsDarkMode(bool isDarkMode) async {
    await _sharedPreferences?.setBool(_isDarkModeKey, isDarkMode);
  }

  /// Get request review after date from shared preferences.
  static DateTime? getRequestReviewAfter() {
    final requestReviewAfterString = _sharedPreferences?.getString(
      _requestReviewAfterKey,
    );
    if (requestReviewAfterString == null) return null;
    return DateTime.parse(requestReviewAfterString);
  }

  /// Set request review after date in shared preferences.
  static Future<void> setRequestReviewAfter(DateTime requestReviewAfter) async {
    await _sharedPreferences?.setString(
      _requestReviewAfterKey,
      requestReviewAfter.toIso8601String(),
    );
  }

  /// Get show bin type icons from shared preferences.
  static bool getShowBinTypeIcons() {
    return _sharedPreferences?.getBool(_showBinTypeIconsKey) ?? true;
  }

  /// Set show bin type icons in shared preferences.
  static Future<void> setShowBinTypeIcons(bool showBinTypeIcons) async {
    await _sharedPreferences?.setBool(_showBinTypeIconsKey, showBinTypeIcons);
  }

  /// Get group by bin from shared preferences.
  static bool getGroupByBin() {
    return _sharedPreferences?.getBool(_groupByBinKey) ?? false;
  }

  /// Set group by bin in shared preferences.
  static Future<void> setGroupByBin(bool groupByBin) async {
    await _sharedPreferences?.setBool(_groupByBinKey, groupByBin);
  }

  /// Get when each council notice was first seen, keyed by
  /// [CouncilNotices.key], from shared preferences.
  static Map<String, DateTime> getNoticeFirstSeen() {
    final json = getSharedPreferenceJson(_noticeFirstSeenKey);
    if (json == null) return {};
    return (json as Map<String, dynamic>).map(
      (key, value) => MapEntry(key, DateTime.parse(value as String)),
    );
  }

  /// Set when each council notice was first seen in shared preferences.
  static Future<void> setNoticeFirstSeen(
    Map<String, DateTime> noticeFirstSeen,
  ) async {
    await setSharedPreferenceJson(
      _noticeFirstSeenKey,
      jsonEncode(
        noticeFirstSeen.map(
          (key, value) => MapEntry(key, value.toIso8601String()),
        ),
      ),
    );
  }

  /// Get the council notices the user has dismissed, keyed by
  /// [CouncilNotices.key], from shared preferences.
  static Set<String> getDismissedNotices() {
    return _sharedPreferences?.getStringList(_dismissedNoticesKey)?.toSet() ??
        {};
  }

  /// Set the council notices the user has dismissed in shared preferences.
  static Future<void> setDismissedNotices(Set<String> dismissedNotices) async {
    await _sharedPreferences?.setStringList(
      _dismissedNoticesKey,
      dismissedNotices.toList(),
    );
  }
}
