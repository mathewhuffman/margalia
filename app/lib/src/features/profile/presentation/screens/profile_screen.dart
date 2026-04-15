import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:margalia_app/src/core/theme/app_colors.dart';
import 'package:margalia_app/src/core/theme/app_spacing.dart';
import 'package:margalia_app/src/core/theme/app_typography.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:margalia_app/src/features/auth/presentation/cubit/auth_state.dart';
import 'package:margalia_app/src/features/profile/presentation/widgets/journey_theme_selector.dart';
import 'package:margalia_app/src/shared/models/app_user.dart';
import 'package:margalia_app/src/shared/widgets/reading_identity_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // In a real app this would come from a profile repository / bloc.
  // For now we keep it local so onboarding selections can be surfaced.
  Set<String> _identities = {'reflective', 'slow'};
  bool _editingIdentity = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Reader profile',
          style: AppTypography.brandMark.copyWith(fontSize: 28),
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout_rounded, size: 20),
            tooltip: 'Sign out',
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final user = state.user;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenH,
              AppSpacing.sm,
              AppSpacing.screenH,
              AppSpacing.xxxl,
            ),
            children: [
              // ── Hero ──
              _ProfileHero(user: user),
              const SizedBox(height: AppSpacing.xxl),

              // ── Reading identity ──
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Reading identity',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _editingIdentity = !_editingIdentity),
                    child: Text(
                      _editingIdentity ? 'Done' : 'Edit',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.copper,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_editingIdentity)
                ReadingIdentityPicker(
                  selected: _identities,
                  onChanged: (s) => setState(() => _identities = s),
                )
              else
                _IdentityPills(selected: _identities),
              const SizedBox(height: AppSpacing.xxl),

              // ── Constellation theme ──
              Text('Constellation theme', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Choose the mood of your journey maps.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.inkSoft(0.6),
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const JourneyThemeSelector(),
              const SizedBox(height: AppSpacing.xxl),

              // ── Emotional stats ──
              Text('Your reading life', style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.md),
              const _ProfileStatCard(
                icon: Icons.auto_stories_rounded,
                title: 'Journeys started',
                value: '0',
                note:
                    'When you begin a book, it will appear here as a constellation of chapters.',
              ),
              const SizedBox(height: AppSpacing.md),
              const _ProfileStatCard(
                icon: Icons.edit_note_rounded,
                title: 'Thoughts left behind',
                value: '0',
                note:
                    'Every highlight, reflection, or voice note you attach to a chapter lives here.',
              ),
              const SizedBox(height: AppSpacing.md),
              const _ProfileStatCard(
                icon: Icons.people_outline_rounded,
                title: 'Shared circles',
                value: 'None yet',
                note:
                    'Book clubs you join will show up here — a quiet space for reading together.',
              ),
              const SizedBox(height: AppSpacing.xxl),

              // ── Philosophy card ──
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.spa_rounded,
                            size: 18,
                            color: AppColors.moss,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Why it looks this way',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'This profile is intentionally light. '
                        'It holds your reading identity and pace without turning '
                        'it into a leaderboard. No follower counts, no streaks '
                        'to protect — just a quiet record of what you have read '
                        'and how it made you feel.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.inkSoft(0.72),
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Hero
// ─────────────────────────────────────────────────────────────────

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.user});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        gradient: AppColors.heroBannerGradient,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProfileAvatar(user: user, radius: 36),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.name ?? 'Reader',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  user?.email ?? '',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _memberSinceLabel(user),
                  style: AppTypography.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.86),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _memberSinceLabel(AppUser? user) {
    final createdAt = user?.createdAt;
    if (createdAt == null) {
      return 'Your reading identity is just getting started.';
    }

    const monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return 'Reader since ${monthNames[createdAt.month - 1]} ${createdAt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────
// Avatar
// ─────────────────────────────────────────────────────────────────

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.user, required this.radius});

  final AppUser? user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = user?.avatarUrl;

    return CircleAvatar(
      radius: radius,
      backgroundColor: Colors.white.withValues(alpha: 0.18),
      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
      child: avatarUrl == null
          ? Text(
              _initials(user?.name),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
    );
  }

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return 'R';
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return 'R';
    return parts.map((p) => p[0].toUpperCase()).join();
  }
}

// ─────────────────────────────────────────────────────────────────
// Identity pills (read-only view)
// ─────────────────────────────────────────────────────────────────

class _IdentityPills extends StatelessWidget {
  const _IdentityPills({required this.selected});

  final Set<String> selected;

  @override
  Widget build(BuildContext context) {
    if (selected.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Text(
          'Tap Edit to choose what kind of reader you are.',
          style: AppTypography.tagline.copyWith(
            fontSize: 13,
            color: AppColors.inkSoft(0.5),
          ),
        ),
      );
    }

    final labels = ReadingIdentityPicker.identities
        .where((id) => selected.contains(id.key))
        .map((id) => id.label)
        .toList();

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: labels.map((label) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.deepSeaSoft(0.08),
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              label,
              style: AppTypography.caption.copyWith(color: AppColors.deepSea),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Stat card — emotional, not dashboard-like
// ─────────────────────────────────────────────────────────────────

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.note,
  });

  final IconData icon;
  final String title;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.deepSeaSoft(0.08),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, size: 20, color: AppColors.deepSea),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    value,
                    style: AppTypography.brandMark.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.inkSoft(0.6),
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
