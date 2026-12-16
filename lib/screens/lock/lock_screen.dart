import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/app_lock.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_type.dart';
import '../../widgets/coin_mark.dart';
import '../../widgets/entry_sheet.dart';

/// Full-screen cover shown while app lock is engaged.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    final unlocked = await ref.read(appLockProvider.notifier).unlock();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = unlocked ? null : 'Could not unlock. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CoinMark(size: 36),
                  const SizedBox(width: 10),
                  Text('Iponna', style: AppType.title.copyWith(fontSize: 28)),
                ],
              ),
              const SizedBox(height: 52),
              const Icon(
                Icons.lock_outline_rounded,
                size: 28,
                color: AppColors.accent,
              ),
              const SizedBox(height: 16),
              Text(
                'Iponna is locked',
                style: AppType.section.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 8),
              Text(
                'Unlock with your device passcode or biometrics to see your ledger.',
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(color: AppColors.secondary),
              ),
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(
                  _message!,
                  style: AppType.meta.copyWith(color: AppColors.negative),
                ),
              ],
              const SizedBox(height: 32),
              EntrySaveButton(
                label: _busy ? 'Waiting for authentication…' : 'Unlock',
                enabled: !_busy,
                onPressed: _unlock,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
