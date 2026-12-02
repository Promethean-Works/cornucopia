import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import 'device_profile.dart';

/// A vision model the app is willing to read receipts with.
class ModelOption {
  const ModelOption(this.name, this.variant, {required this.minRamBytes});

  final String name;
  final LiteRtLmVariant variant;

  /// Smallest total RAM it runs comfortably on (marketed "8 GB" phones report
  /// about 7.3 GB, so the thresholds sit below the marketing numbers).
  final int minRamBytes;

  int get downloadBytes => variant.file.sizeBytes;
}

const _gb = 1024 * 1024 * 1024;

/// Picks which on-device vision models suit a phone.
///
/// Best first. Tiny vision models (under ~2 GB) are left out on purpose: they
/// invent prices, which is worse than falling back to plain OCR.
class ModelPlanner {
  ModelPlanner({List<ModelOption>? ladder}) : ladder = ladder ?? _defaultLadder;

  final List<ModelOption> ladder;

  static final _defaultLadder = <ModelOption>[
    ModelOption(
      'Gemma 4 E4B',
      LiteRtLmModels.gemma4E4bIt.generic,
      minRamBytes: (6.8 * _gb).round(),
    ),
    ModelOption(
      'Gemma 4 E2B',
      LiteRtLmModels.gemma4E2bIt.generic,
      minRamBytes: (4.3 * _gb).round(),
    ),
  ];

  /// Models [device] can run, best first. Empty when it can run none (old
  /// Android, 32-bit CPU, too little or unknown RAM).
  List<ModelOption> viableFor(DeviceProfile device) {
    if (!device.canRunLocalModels) return const [];
    final ram = device.ramBytes;
    if (ram == null) return const [];
    return [
      for (final option in ladder)
        if (ram >= option.minRamBytes) option,
    ];
  }
}
