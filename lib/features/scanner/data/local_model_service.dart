import 'dart:typed_data';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import 'device_profile.dart';
import 'local_receipt_reader.dart';
import 'model_planner.dart';

/// Installs and runs the on-device vision model that reads receipts.
///
/// Uses the most capable vision model the phone can hold (see [ModelPlanner]),
/// stepping down when one fails to load. Runs on the CPU: the GPU path can
/// miscopy digits (one price read as another); CPU keeps them exact.
class LocalModelService {
  static bool _initialised = false;

  /// Registers the inference engine; safe to call repeatedly.
  static Future<void> initialize() async {
    if (_initialised) return;
    await FlutterEdgeAi.initialize(inferenceEngines: [LiteRtLmEngine()]);
    _initialised = true;
  }

  static final planner = ModelPlanner();

  /// The models this phone can run, best first (empty: use basic OCR).
  static Future<List<ModelOption>> viableModels() async =>
      planner.viableFor(await DeviceProfile.detect());

  /// Whether any model this phone can run is already installed.
  static Future<bool> isInstalled() async {
    await initialize();
    for (final o in await viableModels()) {
      if (await FlutterEdgeAi.isModelInstalled(
        o.variant.file.installFilename,
      )) {
        return true;
      }
    }
    return false;
  }

  /// Name of the model the phone would use, or null if it can run none.
  static Future<ModelOption?> bestModel() async =>
      (await viableModels()).firstOrNull;

  /// Downloads the best model the phone can run and proves it loads; when it
  /// does not (out of memory, no usable backend) that file is removed and the
  /// next smaller model is tried. Returns the model now in use.
  static Future<ModelOption> install({
    void Function(ModelOption model, int percent)? onProgress,
  }) async {
    await initialize();
    final options = await viableModels();
    if (options.isEmpty) {
      throw StateError('This phone cannot run an on-device vision model.');
    }
    Object? lastError;
    for (final option in options) {
      try {
        await FlutterEdgeAi.installModelFromCatalog(option.variant)
            .withProgress((p) => onProgress?.call(option, p))
            .install();
        await _load(); // proves the model really runs here
        return option;
      } catch (e) {
        lastError = e;
        try {
          await FlutterEdgeAi.uninstallModel(
            option.variant.file.installFilename,
          );
        } catch (_) {}
      }
    }
    throw StateError('No on-device model could be loaded: $lastError');
  }

  static Future<void> uninstall() async {
    await initialize();
    for (final o in planner.ladder) {
      final name = o.variant.file.installFilename;
      if (await FlutterEdgeAi.isModelInstalled(name)) {
        await FlutterEdgeAi.uninstallModel(name);
      }
    }
  }

  static Future<InferenceModel> _load() => FlutterEdgeAi.getActiveModel(
    maxTokens: 4096,
    supportImage: true,
    preferredBackend: PreferredBackend.cpu,
  );

  /// Opens the model and returns a [SliceAsker] bound to it.
  static Future<SliceAsker> openAsker() async {
    await initialize();
    final model = await _load();
    final format = ResponseFormat.jsonSchema(LocalReceiptReader.schema);
    return (Uint8List jpeg, String prompt) async {
      final chat = await model.openChat(
        supportImage: true,
        maxOutputTokens: 2048,
        responseFormat: format,
        modelType: ModelType.gemma4,
      );
      try {
        await chat.addQueryChunk(
          Message(text: prompt, isUser: true, imageBytes: jpeg),
        );
        final reply = StringBuffer();
        await for (final r in chat.generateChatResponseAsync()) {
          if (r is TextResponse) reply.write(r.token);
        }
        return reply.toString();
      } finally {
        await chat.close();
      }
    };
  }
}
