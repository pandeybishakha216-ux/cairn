import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/mountain_scene.dart';
import '../../models/app_user.dart';

/// XP needed for each level. The gamification teammate can change this.
const xpPerLevel = 500;

/// CAIRN home dashboard: greeting, level/XP, streak, stats,
/// "Start a hike", active quests and nearby trails.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onStartHike, this.onExploreTrails});

  /// Called by the "Start a hike" card (MainShell switches to the Record tab).
  final VoidCallback? onStartHike;

  /// Called by "Explore" next to Trails near you (switches to Explore tab).
  final VoidCallback? onExploreTrails;

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: CairnColors.sand,
        body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const _MessageView(
                icon: Icons.cloud_off,
                message: 'Could not load your profile.\nCheck your internet.',
              );
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: CairnColors.moss),
              );
            }
            final data = snapshot.data!.data();
            if (data == null) {
              return const _MessageView(
                icon: Icons.person_off_outlined,
                message: 'Profile not found.\nTry registering a new account.',
              );
            }

            final user = AppUser.fromMap(data);
            final stats = _Stats.fromMap(data);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                _DashboardHeader(user: user, streakDays: stats.streakDays),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StatsRow(stats: stats),
                      const SizedBox(height: 16),
                      _StartHikeCard(onTap: onStartHike),
                      const SizedBox(height: 28),
                      _SectionTitle(
                        'Active quests',
                        action: 'See all',
                        onAction: () => _comingSoon(context, 'Quests'),
                      ),
                      const SizedBox(height: 12),
                      for (final quest in _sampleQuests)
                        _QuestTile(quest: quest),
                      const SizedBox(height: 18),
                      _SectionTitle(
                        'Trails near you',
                        action: 'Explore',
                        onAction: onExploreTrails,
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                SizedBox(
                  height: 200,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _sampleTrails.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, i) => _TrailCard(
                      trail: _sampleTrails[i],
                      onTap: () => _comingSoon(context, 'Trail details'),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            );
          },
        ),
      ),
    );
  }
}

void _comingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$feature is coming soon')));
}

String _greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning,';
  if (hour < 17) return 'Good afternoon,';
  return 'Good evening,';
}

String _formatNumber(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

/// Reads the `stats` map from the user document. The hike-recording feature
/// fills these in; until then everything shows 0.
class _Stats {
  const _Stats({
    this.totalHikes = 0,
    this.totalDistanceKm = 0,
    this.totalElevationM = 0,
    this.streakDays = 0,
  });

  final int totalHikes;
  final double totalDistanceKm;
  final int totalElevationM;
  final int streakDays;

  factory _Stats.fromMap(Map<String, dynamic> data) {
    final s = (data['stats'] as Map<String, dynamic>?) ?? const {};
    return _Stats(
      totalHikes: (s['totalHikes'] as num?)?.toInt() ?? 0,
      totalDistanceKm: (s['totalDistanceKm'] as num?)?.toDouble() ?? 0,
      totalElevationM: (s['totalElevationM'] as num?)?.toInt() ?? 0,
      streakDays: (s['streakDays'] as num?)?.toInt() ?? 0,
    );
  }
}

class _Quest {
  const _Quest(this.title, this.description, this.progress, this.goal,
      this.xpReward, this.icon);

  final String title;
  final String description;
  final double progress;
  final double goal;
  final int xpReward;
  final IconData icon;
}

class _Trail {
  const _Trail(this.name, this.difficulty, this.distanceKm, this.rating);

  final String name;
  final String difficulty; // Easy | Moderate | Hard
  final double distanceKm;
  final double rating;
}

// TODO(gamification): replace with the user's real quests from Firestore.
const _sampleQuests = [
  _Quest('Weekend Wanderer', 'Hike 10 km this week', 6.5, 10, 150,
      Icons.directions_walk),
  _Quest('Summit Seeker', 'Gain 500 m of elevation', 320, 500, 200,
      Icons.terrain),
  _Quest('Early Bird', 'Start a hike before 7 AM', 0, 1, 100,
      Icons.wb_twilight),
];

// TODO(trails): replace with nearby trails from Firestore + location.
// Sample data only — distances and ratings are placeholders.
const _sampleTrails = [
  _Trail('Shivapuri Peak', 'Moderate', 12, 4.6),
  _Trail('Champadevi Hill', 'Moderate', 9.5, 4.5),
  _Trail('Nagarkot Sunrise Trail', 'Easy', 6, 4.7),
  _Trail('Chandragiri Ridge', 'Hard', 14, 4.4),
];

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.user, required this.streakDays});

  final AppUser user;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final firstName = user.displayName.trim().split(' ').first;
    final xpInLevel = user.xp % xpPerLevel;

    return SizedBox(
      height: 250 + top,
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: MountainPainter()),
          ),
          Positioned(
            top: top + 16,
            left: 20,
            right: 20,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _greeting(),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 14),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            firstName.isEmpty ? 'Hiker' : firstName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StreakChip(days: streakDays),
                  ],
                ),
                const SizedBox(height: 18),
                _LevelCard(level: user.level, xpInLevel: xpInLevel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_fire_department,
              color: Color(0xFFFFB46B), size: 18),
          const SizedBox(width: 4),
          Text(
            '$days day streak',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.level, required this.xpInLevel});

  final int level;
  final int xpInLevel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CairnColors.forest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: CairnColors.sunset,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$level',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Level $level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$xpInLevel / $xpPerLevel XP',
                      style:
                      const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: xpInLevel / xpPerLevel,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    color: const Color(0xFFFFE3B3),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final _Stats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.hiking,
            value: '${stats.totalHikes}',
            label: 'Hikes',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.straighten,
            value: '${_formatNumber(stats.totalDistanceKm)} km',
            label: 'Distance',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.terrain,
            value: '${stats.totalElevationM} m',
            label: 'Elevation',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CairnColors.stone),
      ),
      child: Column(
        children: [
          Icon(icon, color: CairnColors.moss, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: CairnColors.forest,
              ),
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: CairnColors.ink.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartHikeCard extends StatelessWidget {
  const _StartHikeCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: CairnColors.forest,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: CairnColors.sunset,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow_rounded,
                    color: Colors.white, size: 32),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start a hike',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Record your route, earn XP and check in at waypoints',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: CairnColors.forest,
          ),
        ),
        const Spacer(),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(foregroundColor: CairnColors.sunset),
            child: Text(action!,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}

class _QuestTile extends StatelessWidget {
  const _QuestTile({required this.quest});

  final _Quest quest;

  @override
  Widget build(BuildContext context) {
    final fraction = (quest.progress / quest.goal).clamp(0, 1).toDouble();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CairnColors.stone),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: CairnColors.moss.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(quest.icon, color: CairnColors.moss),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        quest.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: CairnColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      '+${quest.xpReward} XP',
                      style: const TextStyle(
                        color: CairnColors.sunset,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  quest.description,
                  style: TextStyle(
                    fontSize: 13,
                    color: CairnColors.ink.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    backgroundColor: CairnColors.stone,
                    color: CairnColors.moss,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatNumber(quest.progress)} / ${_formatNumber(quest.goal)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: CairnColors.ink.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailCard extends StatelessWidget {
  const _TrailCard({required this.trail, this.onTap});

  final _Trail trail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 84,
                width: double.infinity,
                child: CustomPaint(painter: MountainPainter()),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trail.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: CairnColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _DifficultyChip(trail.difficulty),
                        const Spacer(),
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFF2B33D), size: 18),
                        const SizedBox(width: 2),
                        Text(
                          trail.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: CairnColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.straighten,
                            size: 15,
                            color: CairnColors.ink.withValues(alpha: 0.5)),
                        const SizedBox(width: 4),
                        Text(
                          '${_formatNumber(trail.distanceKm)} km',
                          style: TextStyle(
                            fontSize: 13,
                            color: CairnColors.ink.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip(this.difficulty);

  final String difficulty;

  Color get _color => switch (difficulty) {
    'Easy' => CairnColors.moss,
    'Hard' => CairnColors.sunset,
    _ => const Color(0xFFB7822A),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        difficulty,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: _color,
        ),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: CairnColors.moss),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: CairnColors.ink, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}