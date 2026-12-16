import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/backup.dart';
import '../../state/ledger.dart';
import '../../state/onboarding.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/app_card.dart';
import '../../widgets/coin_mark.dart';
import '../../widgets/entry_sheet.dart';

/// First-run get-started tour: what Iponna does and how to recover data.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 3;

  final _pages = PageController();
  int _page = 0;
  bool _restoring = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() => ref.read(onboardingProvider.notifier).complete();

  void _next() {
    if (_page == _pageCount - 1) {
      _finish();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _restore() async {
    if (_restoring) return;
    setState(() => _restoring = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final contents = await pickBackupFile();
      if (contents == null) return;
      ref.read(ledgerProvider.notifier).restoreBackup(contents);
      await _finish();
      messenger.showSnackBar(const SnackBar(content: Text('Backup restored')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('That file is not a valid Iponna backup')),
      );
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Align(
                alignment: Alignment.centerRight,
                child: _page < _pageCount - 1
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton(
                          onPressed: _finish,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.secondary,
                            textStyle: AppType.section,
                          ),
                          child: const Text('Skip'),
                        ),
                      )
                    : null,
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (index) => setState(() => _page = index),
                children: [
                  const _WelcomePage(),
                  const _TourPage(),
                  _BackupPage(onRestore: _restore, restoring: _restoring),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pageCount; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page ? AppColors.accent : AppColors.bar,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: EntrySaveButton(
                label: _page == _pageCount - 1 ? 'Start budgeting' : 'Next',
                enabled: true,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CoinMark(size: 72),
          const SizedBox(height: 20),
          Text('Iponna', style: AppType.title.copyWith(fontSize: 30)),
          const SizedBox(height: 6),
          Text(
            'Ipon na!',
            style: AppType.section.copyWith(
              fontSize: 15,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Track spending, set budgets, and save for the things that matter — all on this device.',
            textAlign: TextAlign.center,
            style: AppType.body.copyWith(
              fontSize: 15,
              height: 1.6,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TourPage extends StatelessWidget {
  const _TourPage();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      children: [
        Text(
          'How Iponna works',
          textAlign: TextAlign.center,
          style: AppType.title,
        ),
        const SizedBox(height: 8),
        Text(
          'Log it, watch your limits, and let the rest take care of itself.',
          textAlign: TextAlign.center,
          style: AppType.body.copyWith(color: AppColors.secondary),
        ),
        const SizedBox(height: 24),
        AppCard(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              _FeatureRow(
                icon: Icons.add_circle_outline_rounded,
                title: 'Log as you go',
                body:
                    'Use the quick actions on Home to add an expense, income or transfer.',
              ),
              Divider(height: 1, thickness: 1, color: AppColors.hairline),
              _FeatureRow(
                icon: Icons.savings_outlined,
                title: 'Set your limits',
                body:
                    'Budgets tracks your monthly cap and per-category limits so you know early when one is close.',
              ),
              Divider(height: 1, thickness: 1, color: AppColors.hairline),
              _FeatureRow(
                icon: Icons.insights_outlined,
                title: 'See where it goes',
                body:
                    'Insights breaks down your spending, and Goals keeps your savings targets in view.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppType.rowTitle),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: AppType.body.copyWith(
                    fontSize: 12,
                    color: AppColors.secondary,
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

class _BackupPage extends StatelessWidget {
  const _BackupPage({required this.onRestore, required this.restoring});

  final VoidCallback onRestore;
  final bool restoring;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      children: [
        const Center(child: CoinMark(size: 48)),
        const SizedBox(height: 20),
        Text(
          'Keep your data safe',
          textAlign: TextAlign.center,
          style: AppType.title,
        ),
        const SizedBox(height: 12),
        Text(
          'Your ledger is stored only on this device. If you uninstall Iponna or lose your phone, it is gone.',
          textAlign: TextAlign.center,
          style: AppType.body.copyWith(
            fontSize: 15,
            height: 1.6,
            color: AppColors.secondary,
          ),
        ),
        const SizedBox(height: 20),
        AppCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.download_outlined, size: 20, color: AppColors.accent),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Save a backup file now and then from Settings → Export backup. Keep it somewhere safe, like Google Drive or your email.',
                  style: AppType.body,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: restoring ? null : onRestore,
          icon: const Icon(Icons.upload_outlined, size: 18),
          label: Text(restoring ? 'Restoring…' : 'Restore a backup'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.accent,
            side: const BorderSide(color: AppColors.hairlineStrong),
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            textStyle: AppType.section,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Already backed up? Restore it here to bring your ledger back.',
          textAlign: TextAlign.center,
          style: AppType.meta,
        ),
      ],
    );
  }
}
