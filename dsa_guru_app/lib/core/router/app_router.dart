import 'package:go_router/go_router.dart';

import '../../features/bank/bank_screen.dart';
import '../../features/curriculum/curriculum_screen.dart';
import '../../features/curriculum/topic_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/lesson/lesson_screen.dart';
import '../../features/practice/problem_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/review/review_screen.dart';
import '../widgets/app_scaffold.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShellScaffold(
          currentIndex: navigationShell.currentIndex,
          onTap: (i) => navigationShell.goBranch(
            i,
            initialLocation: i == navigationShell.currentIndex,
          ),
          child: navigationShell,
        );
      },
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, __) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
                path: '/learn', builder: (_, __) => const CurriculumScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/review', builder: (_, __) => const ReviewScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
                path: '/progress', builder: (_, __) => const ProgressScreen()),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/bank',
      builder: (_, __) => const BankScreen(),
    ),
    GoRoute(
      path: '/topic/:id',
      builder: (_, state) => TopicScreen(topicId: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/topic/:id/lesson/:lessonId',
      builder: (_, state) => LessonScreen(
        topicId: state.pathParameters['id']!,
        lessonId: state.pathParameters['lessonId']!,
      ),
    ),
    GoRoute(
      path: '/topic/:id/problem/:problemId',
      builder: (_, state) => ProblemScreen(
        topicId: state.pathParameters['id']!,
        problemId: state.pathParameters['problemId']!,
      ),
    ),
  ],
);
