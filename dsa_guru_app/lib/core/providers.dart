import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/curriculum.dart';
import '../data/models/content.dart';
import '../data/models/pattern.dart';
import '../data/models/progress.dart';
import '../data/models/review_item.dart';
import '../data/repositories/content_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/review_repository.dart';
import '../data/services/api_client.dart';
import '../data/services/local_store.dart';

/// Injected at app start (overridden in main after async init).
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw UnimplementedError('localStoreProvider must be overridden'),
);

/// Returns the current time; overridable in tests to control streaks/SRS.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(ref.watch(apiClientProvider)),
);

// --- Content (async, cached) ---

final curriculumProvider = FutureProvider<Curriculum>(
  (ref) => ref.watch(contentRepositoryProvider).getCurriculum(),
);

final bankProvider = FutureProvider<Curriculum>(
  (ref) => ref.watch(contentRepositoryProvider).getBank(),
);

final topicProvider = FutureProvider.family<Topic, String>(
  (ref, id) => ref.watch(contentRepositoryProvider).getTopic(id),
);

final patternsProvider = FutureProvider<List<Pattern>>(
  (ref) => ref.watch(contentRepositoryProvider).getPatterns(),
);

// --- Local state (gamification + spaced repetition) ---

final progressProvider =
    NotifierProvider<ProgressNotifier, UserProgress>(ProgressNotifier.new);

final reviewProvider =
    NotifierProvider<ReviewNotifier, List<ReviewItem>>(ReviewNotifier.new);
