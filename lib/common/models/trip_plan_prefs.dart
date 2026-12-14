import 'package:meta/meta.dart';

/// How much a day holds.
enum PlanPace {
  relaxed(maxPerDay: 3, stayMinutes: 105, maxWalkKm: 5),
  balanced(maxPerDay: 4, stayMinutes: 90, maxWalkKm: 8),
  packed(maxPerDay: 6, stayMinutes: 70, maxWalkKm: 12);

  const PlanPace({
    required this.maxPerDay,
    required this.stayMinutes,
    required this.maxWalkKm,
  });

  /// Most stops a day gets when the plan is built.
  final int maxPerDay;

  /// Time planned at each stop.
  final int stayMinutes;

  /// Above this much walking in a day, the plan check calls it full.
  final double maxWalkKm;
}

/// When a day starts.
enum PlanStart {
  early(9 * 60),
  normal(10 * 60),
  late(11 * 60 + 30);

  const PlanStart(this.minute);

  /// Minutes after midnight of the first stop.
  final int minute;
}

/// The group's answers from the plan assistant, stored with the day plan
/// (`tripPlan.prefs`), so every member's plan and times follow them.
@immutable
class TripPlanPrefs {
  const TripPlanPrefs({
    this.pace = PlanPace.balanced,
    this.start = PlanStart.normal,
    this.halfEdgeDays = false,
    this.lunch = false,
  });

  final PlanPace pace;
  final PlanStart start;

  /// Fewer stops on the first and the last day (arrival and departure).
  final bool halfEdgeDays;

  /// One restaurant or café from the wishlist at midday on each day.
  final bool lunch;

  TripPlanPrefs copyWith({
    PlanPace? pace,
    PlanStart? start,
    bool? halfEdgeDays,
    bool? lunch,
  }) =>
      TripPlanPrefs(
        pace: pace ?? this.pace,
        start: start ?? this.start,
        halfEdgeDays: halfEdgeDays ?? this.halfEdgeDays,
        lunch: lunch ?? this.lunch,
      );

  /// Unknown values (a newer app version) fall back to the defaults.
  factory TripPlanPrefs.fromJson(Map<String, dynamic> json) => TripPlanPrefs(
        pace: PlanPace.values.asNameMap()[json['pace']] ?? PlanPace.balanced,
        start: PlanStart.values.asNameMap()[json['start']] ?? PlanStart.normal,
        halfEdgeDays: json['halfEdgeDays'] == true,
        lunch: json['lunch'] == true,
      );

  Map<String, dynamic> toJson() => {
        'pace': pace.name,
        'start': start.name,
        'halfEdgeDays': halfEdgeDays,
        'lunch': lunch,
      };

  @override
  bool operator ==(Object other) =>
      other is TripPlanPrefs &&
      other.pace == pace &&
      other.start == start &&
      other.halfEdgeDays == halfEdgeDays &&
      other.lunch == lunch;

  @override
  int get hashCode => Object.hash(pace, start, halfEdgeDays, lunch);
}
