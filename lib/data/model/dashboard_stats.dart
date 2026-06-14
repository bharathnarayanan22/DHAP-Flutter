/// Aggregated counts for the home dashboard, served by `GET /dashboard/stats`.
///
/// Replaces the old "download every task/user/resource then count on-device"
/// path. Also cached locally (see DashboardStatsDbHelper) so the dashboard can
/// show the last-known figures while offline.
class DashboardStats {
  final TaskStats tasks;
  final VolunteerStats volunteers;
  final RequestStats requests;
  final ResourceStats resources;

  const DashboardStats({
    required this.tasks,
    required this.volunteers,
    required this.requests,
    required this.resources,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) => DashboardStats(
        tasks: TaskStats.fromJson(_map(json['tasks'])),
        volunteers: VolunteerStats.fromJson(_map(json['volunteers'])),
        requests: RequestStats.fromJson(_map(json['requests'])),
        resources: ResourceStats.fromJson(_map(json['resources'])),
      );

  /// Round-trips through the same shape as [fromJson] for the Couchbase cache.
  Map<String, dynamic> toMap() => {
        'tasks': tasks.toMap(),
        'volunteers': volunteers.toMap(),
        'requests': requests.toMap(),
        'resources': resources.toMap(),
      };

  factory DashboardStats.fromMap(Map<String, dynamic> map) =>
      DashboardStats.fromJson(map);
}

class TaskStats {
  final int total;
  final int pending;
  final int inProgress;
  final int inVerification;
  final int completed;

  const TaskStats({
    required this.total,
    required this.pending,
    required this.inProgress,
    required this.inVerification,
    required this.completed,
  });

  factory TaskStats.fromJson(Map<String, dynamic> j) => TaskStats(
        total: _int(j['total']),
        pending: _int(j['pending']),
        inProgress: _int(j['inProgress']),
        inVerification: _int(j['inVerification']),
        completed: _int(j['completed']),
      );

  Map<String, dynamic> toMap() => {
        'total': total,
        'pending': pending,
        'inProgress': inProgress,
        'inVerification': inVerification,
        'completed': completed,
      };
}

class VolunteerStats {
  final int active;
  final int total;

  const VolunteerStats({required this.active, required this.total});

  factory VolunteerStats.fromJson(Map<String, dynamic> j) => VolunteerStats(
        active: _int(j['active']),
        total: _int(j['total']),
      );

  Map<String, dynamic> toMap() => {'active': active, 'total': total};
}

class RequestStats {
  final int total;
  final int pending;
  final int accepted;

  const RequestStats({
    required this.total,
    required this.pending,
    required this.accepted,
  });

  factory RequestStats.fromJson(Map<String, dynamic> j) => RequestStats(
        total: _int(j['total']),
        pending: _int(j['pending']),
        accepted: _int(j['accepted']),
      );

  Map<String, dynamic> toMap() =>
      {'total': total, 'pending': pending, 'accepted': accepted};
}

class ResourceStats {
  final int total;
  final int food;
  final int water;
  final int medicine;
  final int shelter;

  const ResourceStats({
    required this.total,
    required this.food,
    required this.water,
    required this.medicine,
    required this.shelter,
  });

  factory ResourceStats.fromJson(Map<String, dynamic> j) => ResourceStats(
        total: _int(j['total']),
        food: _int(j['food']),
        water: _int(j['water']),
        medicine: _int(j['medicine']),
        shelter: _int(j['shelter']),
      );

  Map<String, dynamic> toMap() => {
        'total': total,
        'food': food,
        'water': water,
        'medicine': medicine,
        'shelter': shelter,
      };
}

Map<String, dynamic> _map(dynamic v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

int _int(dynamic v) => (v as num?)?.toInt() ?? 0;
