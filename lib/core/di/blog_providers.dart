part of 'providers.dart';

final blogPromptProvider = Provider<BlogPromptBuilder>((ref) => DefaultBlogPrompt.new);

@visibleForTesting
final blogRepositoryProvider = Provider<BlogRepository>(
  (ref) => BlogRepositoryImpl(
    ClovaStudioApi(ref.watch(clovaStudioDioProvider)),
    ref.watch(imageStorageProvider),
    ref.watch(blogPromptProvider),
  ),
);

@visibleForTesting
final userRoleRepositoryProvider = Provider<UserRoleRepository>((ref) => const UserRoleRepositoryImpl());

final blogUseCaseProvider = Provider<BlogUseCase>(
  (ref) => BlogUseCase(
    ref.watch(blogRepositoryProvider),
    ref.watch(propertyRepositoryProvider),
    ref.watch(userRoleRepositoryProvider),
  ),
);
