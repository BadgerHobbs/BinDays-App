// External Imports
import 'dart:math';
import 'package:bindays_client/models/bin_day.dart';
import 'package:bindays_client/models/notice.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

// Internal Imports
import 'package:bindays_app/data/council_notices.dart';
import 'package:bindays_app/data/models/bin_collection_notification.dart';
import 'package:bindays_app/data/models/cancellation_token.dart';
import 'package:bindays_app/data/shared_preferences_manager.dart';
import 'package:bindays_app/misc/navigators.dart';
import 'package:bindays_app/notifiers/global_notifiers.dart';

/// What notifications are scheduled from for one saved location.
typedef _LocationSchedule =
    ({
      String id,
      String name,
      String councilName,
      List<BinDay> binDays,
      List<Notice> notices,
    });

/// A heads-up about a council notice, identified by its
/// [CouncilNotices.headsUpKey].
typedef _NoticeHeadsUp =
    ({
      String key,
      DateTime dateTime,
      String title,
      String body,
      String payload,
    });

/// Manages the scheduling and handling of local notifications.
class NotificationsManager {
  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// iOS limits scheduled notifications to 64. Reserve 1 slot for the
  /// "no more notifications" reminder.
  static const int _maxBinCollectionNotifications = 63;

  /// Prefix of a notification payload that shows a council notice, followed
  /// by the notice's [CouncilNotices.headsUpKey].
  static const String _noticePayloadPrefix = 'notice:';

  /// The [CouncilNotices.headsUpKey] of the notice a tapped heads-up asks to
  /// show. The bin days screen for the notice's address opens it when it is
  /// built, then clears this.
  static String? pendingNoticeKey;

  /// Token for the currently active scheduling operation. Cancelled when
  /// a new scheduling call supersedes it.
  static CancellationToken? _activeCancellationToken;

  static const notificationDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'bin_collection_notifications',
      'Bin Collection Notifications',
      channelDescription: "Notifications for upcoming bin collections.",
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
      styleInformation: BigTextStyleInformation(''),
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> init({bool requestPermissions = true}) async {
    // Android initialisation settings
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('notification_icon');

    // Ios initialisation settings
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings();

    // Combine Android and ios settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
        );

    // Initialize timezones
    tz.initializeTimeZones();

    // Initialize the plugin, routing notification taps to the associated
    // address.
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    if (requestPermissions) {
      _requestPermissions();
    }
  }

  /// Handles a notification tap while the app is running: selects the
  /// associated address (carried in the payload) and shows the bin days
  /// screen for it, with the council notice a heads-up is about.
  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    _openLocation(_getLocationId(payload));

    // Set after navigating, so the rebuilt bin days screen shows the notice.
    pendingNoticeKey = _getNoticeKey(payload);
  }

  /// Gets the [CouncilNotices.headsUpKey] of the notice a heads-up [payload]
  /// is about, or null if it isn't a heads-up.
  static String? _getNoticeKey(String? payload) {
    if (payload == null || !payload.startsWith(_noticePayloadPrefix)) {
      return null;
    }

    return payload.substring(_noticePayloadPrefix.length);
  }

  /// Gets the address id from a notification [payload].
  static String? _getLocationId(String? payload) {
    final key = _getNoticeKey(payload);
    return key == null ? payload : key.substring(0, key.indexOf('|'));
  }

  /// Selects the location [locationId] (if it exists) and navigates to the
  /// bin days screen so it is shown.
  static void _openLocation(String? locationId) {
    if (locationId == null || locationId.isEmpty) return;

    final exists = globalStateNotifier.locations.any((l) => l.id == locationId);
    if (!exists) return;

    globalStateNotifier.setSelectedLocation(locationId);

    final context = navigatorKey.currentContext;
    if (context != null) {
      navigateToBinDaysPage(context);
    }
  }

  /// If the app was launched by tapping a notification, persist the associated
  /// address as the selected one so the first bin days screen opens on it.
  /// Call after shared preferences are loaded and before the app is built.
  static Future<void> applyLaunchSelection() async {
    final details =
        await flutterLocalNotificationsPlugin
            .getNotificationAppLaunchDetails();
    if (!(details?.didNotificationLaunchApp ?? false)) return;

    final payload = details!.notificationResponse?.payload;
    final locationId = _getLocationId(payload);
    if (locationId == null || locationId.isEmpty) return;

    pendingNoticeKey = _getNoticeKey(payload);
    await SharedPreferencesManager.setSelectedLocationId(locationId);
  }

  /// Request device permissions
  static void _requestPermissions() {
    flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static final _random = Random();

  /// Generates a random notification ID.
  static int _generateNotificationId() => _random.nextInt(1 << 31);

  /// Generates a stable, deterministic notification ID from [seed] so repeated
  /// background fetches (in fresh isolates) replace the existing notification
  /// rather than stacking new ones.
  static int _stableNotificationId(String seed) {
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// Gets the notification body for the given bin day and notification,
  /// mentioning the council's notice when one of [notices] covers the day.
  static String _getNotificationBody(
    BinDay binDay,
    BinCollectionNotification binCollectionNotification,
    String locationName,
    String councilName,
    List<Notice> notices,
  ) {
    // Join bin names together by ',' except the last one which is 'and'
    String binsToCollect = binDay.bins
        .map((bin) => bin.name)
        .join(', ')
        .replaceFirst(RegExp(r', ([^,]+)$'), ' and ${binDay.bins.last.name}');

    // Timeframe (today, tomorrow, in N days)
    final daysBefore =
        binCollectionNotification.durationBeforeCollection.inDays;
    final timeframe =
        daysBefore == 0
            ? "today"
            : daysBefore == 1
            ? "tomorrow"
            : "in $daysBefore days";

    final plurality = binDay.bins.length == 1 ? "" : "s";

    final body =
        "Collection of your $binsToCollect bin$plurality "
        "at $locationName is $timeframe.";

    if (!CouncilNotices.coversDate(notices, binDay.date)) {
      return body;
    }

    return "$body ${CouncilNotices.reminderLine(councilName)}";
  }

  /// Schedules all bin collection notifications.
  ///
  /// Checks [cancellationToken] after each async gap; if cancelled, stops
  /// early and lets the newer call take over.
  static Future<void> _scheduleBinCollectionNotifications(
    List<BinCollectionNotification> binCollectionNotifications,
    List<_LocationSchedule> locationBinDays,
    CancellationToken cancellationToken,
  ) async {
    // Cancel only pending (not yet delivered) notifications, preserving
    // any active notifications already showing in the notification tray.
    final pendingNotifications =
        await flutterLocalNotificationsPlugin.pendingNotificationRequests();
    await Future.wait(
      pendingNotifications.map(
        (n) => flutterLocalNotificationsPlugin.cancel(n.id),
      ),
    );
    if (cancellationToken.isCancelled) return;

    final now = DateTime.now();
    final activeNotifications =
        binCollectionNotifications.where((n) => n.enabled).toList();

    // Flatten all bin days across every location for the reminder anchor.
    final allBinDates = locationBinDays
        .expand((location) => location.binDays)
        .map((binDay) => binDay.date)
        .toList();

    if (activeNotifications.isEmpty || allBinDates.isEmpty) {
      return;
    }

    // Build all candidate tuples across every location, filtering out past
    // notifications, then sort by date ascending.
    final candidates =
        <
          ({
            DateTime dateTime,
            BinDay binDay,
            BinCollectionNotification notification,
            String locationId,
            String locationName,
            String councilName,
            List<Notice> notices,
          })
        >[];

    for (final binCollectionNotification in activeNotifications) {
      for (final location in locationBinDays) {
        for (final binDay in location.binDays) {
          final notificationDate = binDay.date.subtract(
            binCollectionNotification.durationBeforeCollection,
          );
          final notificationDateTime = DateTime(
            notificationDate.year,
            notificationDate.month,
            notificationDate.day,
            binCollectionNotification.time.hour,
            binCollectionNotification.time.minute,
          );

          if (notificationDateTime.isAfter(now)) {
            candidates.add((
              dateTime: notificationDateTime,
              binDay: binDay,
              notification: binCollectionNotification,
              locationId: location.id,
              locationName: location.name,
              councilName: location.councilName,
              notices: location.notices,
            ));
          }
        }
      }
    }

    // Sort by date ascending so earliest notifications are scheduled first
    candidates.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    // A heads-up for each current council notice, so users who rarely open
    // the app still hear about changes the council has published.
    final headsUps = await _getNoticeHeadsUps(
      locationBinDays,
      activeNotifications.first,
      now,
    );
    if (cancellationToken.isCancelled) return;

    // Truncate to the iOS limit, reserving 1 slot for the reminder and one
    // for each heads-up
    final toSchedule = candidates
        .take(_maxBinCollectionNotifications - headsUps.length)
        .toList();

    for (final headsUp in headsUps) {
      if (cancellationToken.isCancelled) return;

      await flutterLocalNotificationsPlugin.zonedSchedule(
        _stableNotificationId('notice:${headsUp.key}'),
        headsUp.title,
        headsUp.body,
        tz.TZDateTime.from(headsUp.dateTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: headsUp.payload,
      );
    }

    for (final candidate in toSchedule) {
      if (cancellationToken.isCancelled) return;

      final notificationBody = _getNotificationBody(
        candidate.binDay,
        candidate.notification,
        candidate.locationName,
        candidate.councilName,
        candidate.notices,
      );
      final plurality = candidate.binDay.bins.length == 1 ? "" : "s";

      await flutterLocalNotificationsPlugin.zonedSchedule(
        _generateNotificationId(),
        'Upcoming Bin Collection$plurality',
        notificationBody,
        tz.TZDateTime.from(candidate.dateTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: candidate.locationId,
      );
    }

    if (cancellationToken.isCancelled) return;

    // Anchor for the reminder: the last scheduled notification's bin day if
    // any were scheduled (earlier, since we cap at 63), otherwise the last
    // bin collection day across all locations. Whichever is earlier ensures
    // the reminder fires as soon as notifications run out.
    final lastBinDate = allBinDates.reduce((a, b) => a.isAfter(b) ? a : b);
    final anchorDate =
        toSchedule.isNotEmpty ? toSchedule.last.binDay.date : lastBinDate;

    final reminderNotification = activeNotifications.first;
    final reminderDateTime = DateTime(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
      reminderNotification.time.hour,
      reminderNotification.time.minute,
    ).add(const Duration(days: 1));

    if (reminderDateTime.isAfter(now)) {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        _generateNotificationId(),
        'Scheduled Notifications Reminder',
        'There are no more scheduled bin collection notifications. Open the app to refresh.',
        tz.TZDateTime.from(reminderDateTime, tz.local),
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  /// Gets the heads-ups still to send for the current council notices of
  /// every location in [locationBinDays], at the time of [reminder].
  ///
  /// Records when each notice was first seen, so a notice that starts soon
  /// gets one heads-up at the next reminder time rather than one on every
  /// refresh, and forgets notices once they have ended.
  static Future<List<_NoticeHeadsUp>> _getNoticeHeadsUps(
    List<_LocationSchedule> locationBinDays,
    BinCollectionNotification reminder,
    DateTime now,
  ) async {
    final firstSeen = SharedPreferencesManager.getNoticeFirstSeen();
    final currentKeys = <String>{};
    final headsUps = <_NoticeHeadsUp>[];

    for (final location in locationBinDays) {
      for (final notice in CouncilNotices.current(location.notices, now)) {
        final key = CouncilNotices.headsUpKey(location.id, notice);
        currentKeys.add(key);

        final dateTime = CouncilNotices.headsUpTime(
          notice,
          firstSeen.putIfAbsent(key, () => now),
          reminder.time.hour,
          reminder.time.minute,
        );
        if (!dateTime.isAfter(now)) {
          continue;
        }

        headsUps.add((
          key: key,
          dateTime: dateTime,
          title: CouncilNotices.headsUpTitle(location.councilName),
          body: CouncilNotices.headsUpText(
            location.councilName,
            location.name,
          ),
          payload: '$_noticePayloadPrefix$key',
        ));
      }
    }

    // Forget notices that have ended. A notice missing from one refresh (its
    // page briefly down, say) keeps its entry so it isn't sent again.
    firstSeen.removeWhere(
      (key, _) =>
          !currentKeys.contains(key) && CouncilNotices.hasKeyEnded(key, now),
    );
    await SharedPreferencesManager.setNoticeFirstSeen(firstSeen);

    return headsUps;
  }

  /// Shows an immediate notification informing the user that a specific
  /// saved address must be re-selected because the council's data format has
  /// changed.
  ///
  /// Uses a stable per-location notification ID so repeated background fetches
  /// replace the existing notification rather than creating duplicates.
  static Future<void> showCollectorUpdateNotification(
    String locationId,
    String locationName,
  ) async {
    await flutterLocalNotificationsPlugin.show(
      _stableNotificationId('outdated:$locationId'),
      'Council Website Changed',
      "Your council for '$locationName' has changed their website and your "
          "saved address is no longer compatible. Open BinDays to re-select "
          "your address and continue receiving bin collections.",
      notificationDetails,
      payload: locationId,
    );
  }

  /// Shows an immediate notification informing the user that a specific saved
  /// address's council is no longer supported because the collector has been
  /// removed.
  ///
  /// Uses a stable per-location notification ID so repeated background fetches
  /// replace the existing notification rather than creating duplicates.
  static Future<void> showCollectorNoLongerSupportedNotification(
    String locationId,
    String locationName,
  ) async {
    await flutterLocalNotificationsPlugin.show(
      _stableNotificationId('unsupported:$locationId'),
      'Council No Longer Supported',
      "Your council for '$locationName' has changed their website and "
          "automatic bin day lookups are currently unavailable. Open BinDays "
          "for more details.",
      notificationDetails,
      payload: locationId,
    );
  }

  /// Schedules all bin collection notifications from global state, merging the
  /// bin days of every saved location into one shared schedule.
  ///
  /// If a scheduling operation is already in progress, it is cancelled
  /// and a new one begins immediately.
  static Future<void> scheduleBinCollectionNotifications() async {
    // Fetch notifications and the bin days of every saved location.
    final binCollectionNotifications = globalStateNotifier.notifications ?? [];
    final locationBinDays = globalStateNotifier.locations
        .map(
          (location) => (
            id: location.id,
            name: location.displayName,
            councilName: location.collector.name,
            binDays: location.binDays ?? <BinDay>[],
            notices: globalStateNotifier.shownNotices(location),
          ),
        )
        .toList();

    // Cancel any in-flight scheduling operation
    _activeCancellationToken?.cancel();
    final cancellationToken = CancellationToken();
    _activeCancellationToken = cancellationToken;

    await _scheduleBinCollectionNotifications(
      binCollectionNotifications,
      locationBinDays,
      cancellationToken,
    );
  }
}
