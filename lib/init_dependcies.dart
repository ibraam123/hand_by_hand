import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hand_by_hand/core/utils/helper/theme_cubit.dart';
import 'package:hand_by_hand/features/accessible_places/data/data_sources/remote_data_source/places_remote.dart';
import 'package:hand_by_hand/features/accessible_places/domain/repos/place_repo.dart';
import 'package:hand_by_hand/features/auth/data/repo/user_repo.dart';
import 'package:hand_by_hand/features/community/data/data_sources/remote/posts_remote.dart';
import 'package:hand_by_hand/features/community/presenation/logic/comments_cubit.dart';
import 'package:hand_by_hand/features/community/presenation/logic/message_cubit.dart';
import 'package:hand_by_hand/features/community/presenation/logic/voice_player_cubit.dart';
import 'package:hand_by_hand/features/community/presenation/logic/voice_recorder_cubit.dart';
import 'package:hand_by_hand/features/community/presenation/logic/posts_cubit.dart';
import 'package:hand_by_hand/features/home/presentation/logic/favorites_cubit.dart';
import 'package:hand_by_hand/features/home/presentation/logic/notifications_cubit.dart';
import 'package:hand_by_hand/features/home/presentation/logic/profile_cubit.dart';
import 'package:hand_by_hand/features/map/data/data_sources/local/geolocator_location_remote.dart';
import 'package:hand_by_hand/features/map/data/data_sources/remote/ors_routing_remote.dart';
import 'package:hand_by_hand/features/map/data/repos/location_repo_impl.dart';
import 'package:hand_by_hand/features/map/data/repos/routing_repo_impl.dart';
import 'package:hand_by_hand/features/map/domain/repos/location_repo.dart';
import 'package:hand_by_hand/features/map/domain/repos/routing_repo.dart';
import 'package:hand_by_hand/features/map/presentation/logic/map_cubit.dart';
import 'package:hand_by_hand/features/notification/data/local_data_source/notification_local_data_source.dart';
import 'package:hand_by_hand/features/notification/data/models/notification_model.dart';
import 'package:hand_by_hand/features/sign_language/domain/repos/sign_lesson_repo.dart';
import 'package:hive_flutter/adapters.dart';

import 'core/services/progress_service.dart';
import 'features/accessible_places/data/repos/place_repo_impl.dart';
import 'features/accessible_places/presentation/logic/place_cubit.dart';
import 'features/auth/domain/repo/user_repo_impl.dart';
import 'features/auth/presentation/logic/auth_cubit.dart';
import 'features/community/data/repos/messages_repo.dart';
import 'features/community/data/repos/posts_repo_impl.dart';
import 'features/community/domain/repos/posts_repo.dart';
import 'features/community/domain/usecases/add_comment_usecase.dart';
import 'features/community/domain/usecases/add_like_usecase.dart';
import 'features/community/domain/usecases/add_post_usecase.dart';
import 'features/home/data/data_sources/local/profile_local_data_source.dart';
import 'features/home/data/repo/favorites_repo_impl.dart';
import 'features/home/data/repo/profile_repo_impl.dart';
import 'features/home/domain/repo/favorites_repo.dart';
import 'features/home/domain/repo/profile_repo.dart';
import 'features/home/domain/usecases/get_profile_use_case.dart';
import 'features/home/domain/usecases/save_profile_use_case.dart';
import 'features/notification/firebase_api.dart';
import 'features/role_model/data/data_sources/role_model_remote_data_source.dart';
import 'features/role_model/data/repos/roole_model_repo_impl.dart';
import 'features/role_model/domain/repos/role_model_repo.dart';
import 'features/role_model/presenatation/logic/role_model_cubit.dart';
import 'features/sign_language/data/data_sources/sign_language_remote_data_source.dart';
import 'features/sign_language/data/repos/sign_lesson_repo_impl.dart';
import 'package:hand_by_hand/core/services/audio/voice_file_service.dart';
import 'package:hand_by_hand/core/services/audio/voice_player_service.dart';
import 'package:hand_by_hand/core/services/audio/voice_recorder_service.dart';
import 'features/sign_language/presentation/logic/sign_language_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt serviceLocator = GetIt.instance;

Future<void> init() async {
  await Hive.initFlutter();

  Hive.registerAdapter(NotificationModelAdapter());
  await MobileAds.instance.initialize();

  final favoritesBox = await Hive.openBox<bool>('favorites');
  final notificationsBox = await Hive.openBox<NotificationModel>(
    'notifications',
  );



  serviceLocator.registerLazySingleton<Box<bool>>(() => favoritesBox);
  serviceLocator.registerLazySingleton<Box<NotificationModel>>(
    () => notificationsBox,
  );

  serviceLocator.registerLazySingleton<NotificationLocalDataSource>(
    () => NotificationLocalDataSourceImpl(),
  );

  serviceLocator.registerLazySingleton<NotificationsCubit>(
    () => NotificationsCubit(serviceLocator<NotificationRepository>()),
  );

  serviceLocator.registerLazySingleton<NotificationRepository>(
    () => NotificationRepository(localDataSource: serviceLocator()),
  );
  serviceLocator.registerLazySingleton<FirebaseMessaging>(
    () => FirebaseMessaging.instance,
  );
  serviceLocator.registerLazySingleton<FirebaseApi>(
    () => FirebaseApi(
        localDataSource: serviceLocator(),
        firebaseMessaging: serviceLocator()
    ),
  );

  // Voice messages: local file storage + recording + playback
  serviceLocator.registerLazySingleton<VoiceFileService>(
    () => VoiceFileService(),
  );
  serviceLocator.registerLazySingleton<VoiceRecorderService>(
    () => VoiceRecorderService(serviceLocator<VoiceFileService>()),
  );
  serviceLocator.registerLazySingleton<VoicePlayerService>(
    () => VoicePlayerService(),
  );

  serviceLocator.registerLazySingleton<VoiceRecorderCubit>(
    () => VoiceRecorderCubit(serviceLocator<VoiceRecorderService>()),
  );
  serviceLocator.registerLazySingleton<VoicePlayerCubit>(
    () => VoicePlayerCubit(serviceLocator<VoicePlayerService>()),
  );

  serviceLocator.registerLazySingleton<CommunityChatRepository>(
    () => CommunityChatRepositoryImpl(
      serviceLocator<FirebaseFirestore>(),
      serviceLocator<FirebaseAuth>(),
    ),
  );

  serviceLocator.registerFactory<MessageCubit>(
    () => MessageCubit(
      serviceLocator<CommunityChatRepository>(),
      voiceFileService: serviceLocator<VoiceFileService>(),
    ),
  );

  serviceLocator.registerFactory<CommentsCubit>(
    () => CommentsCubit(serviceLocator<PostsRemote>()),
  );

  // ✅ Firebase
  serviceLocator.registerLazySingleton<FirebaseAuth>(
    () => FirebaseAuth.instance,
  );
  serviceLocator.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // ✅ Third-party Auth
  serviceLocator.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn.instance,
  );
  // ✅ Data Sources
  serviceLocator.registerLazySingleton<RoleModelRemoteDataSource>(
    () => RoleModelRemoteDataSourceImpl(serviceLocator<FirebaseFirestore>()),
  );
  serviceLocator.registerLazySingleton<SignLanguageRemoteDataSource>(
    () => SignLanguageRemoteDataSourceImpl(serviceLocator<FirebaseFirestore>()),
  );

  serviceLocator.registerLazySingleton<RoleModelRepository>(
    () => RoleModelRepositoryImpl(serviceLocator<RoleModelRemoteDataSource>()),
  );

  serviceLocator.registerLazySingleton<SignLessonRepo>(
    () => SignLessonRepoImpl(serviceLocator<SignLanguageRemoteDataSource>()),
  );

  serviceLocator.registerLazySingleton<PlacesRemote>(
    () => PlacesRemoteImpl(serviceLocator<FirebaseFirestore>()),
  );

  serviceLocator.registerLazySingleton<PlaceRepository>(
    () => PlaceRepositoryImpl(serviceLocator<PlacesRemote>()),
  );

  serviceLocator.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(serviceLocator<FirebaseFirestore>()),
  );

  serviceLocator.registerFactory<AuthCubit>(
    () => AuthCubit(
      serviceLocator<FirebaseAuth>(),
      serviceLocator<GoogleSignIn>(),
      serviceLocator<UserRepository>(),
    ),
  );

  serviceLocator.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(serviceLocator<SharedPreferences>()),
  );

  serviceLocator.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(serviceLocator<ProfileLocalDataSource>()),
  );

  serviceLocator.registerLazySingleton<GetProfileUseCase>(
    () => GetProfileUseCase(serviceLocator<ProfileRepository>()),
  );
  serviceLocator.registerLazySingleton<SaveProfileUseCase>(
    () => SaveProfileUseCase(serviceLocator<ProfileRepository>()),
  );

  serviceLocator.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(
      getProfileUseCase: serviceLocator<GetProfileUseCase>(),
      saveProfileUseCase: serviceLocator<SaveProfileUseCase>(),
    ),
  );

  serviceLocator.registerLazySingleton<FavoritesRepository>(
    () => FavoritesRepositoryImpl(serviceLocator<Box<bool>>()),
  );

  serviceLocator.registerFactory<FavoritesCubit>(
    () => FavoritesCubit(serviceLocator<FavoritesRepository>()),
  );

  serviceLocator.registerLazySingleton<PostsRemote>(
    () => PostsRemoteImpl(
      serviceLocator<FirebaseFirestore>(),
      serviceLocator<FirebaseAuth>(),
    ),
  );
  serviceLocator.registerLazySingleton<PostsRepo>(
    () => PostsRepoImpl(serviceLocator<PostsRemote>()),
  );
  serviceLocator.registerLazySingleton<AddLikeUseCase>(
    () => AddLikeUseCase(serviceLocator<PostsRepo>()),
  );
  serviceLocator.registerLazySingleton<AddCommentUseCase>(
    () => AddCommentUseCase(serviceLocator<PostsRepo>()),
  );
  serviceLocator.registerLazySingleton<AddPostUseCase>(
    () => AddPostUseCase(serviceLocator<PostsRepo>()),
  );

  serviceLocator.registerFactory<PostsCubit>(
    () => PostsCubit(
      repo: serviceLocator<PostsRepo>(),
      addLikeUseCase: serviceLocator<AddLikeUseCase>(),
      addCommentUseCase: serviceLocator<AddCommentUseCase>(),
      addPostUseCase: serviceLocator<AddPostUseCase>(),
    ),
  );

  serviceLocator.registerFactory<RoleModelCubit>(
    () => RoleModelCubit(serviceLocator<RoleModelRepository>()),
  );

  serviceLocator.registerLazySingleton<ProgressService>(
    () => ProgressService(serviceLocator<UserRepository>()),
  );

  serviceLocator.registerFactory<SignLanguageCubit>(
    () => SignLanguageCubit(
      serviceLocator<SignLessonRepo>(),
      serviceLocator<ProgressService>(),
    ),
  );

  serviceLocator.registerFactory<PlaceCubit>(
    () => PlaceCubit(
      serviceLocator<PlaceRepository>(),
      serviceLocator<ProgressService>(),
    ),
  );

  // ✅ Map feature (routing, location, places map screen)
  serviceLocator.registerLazySingleton<OrsRoutingRemote>(
    () => OrsRoutingRemote(),
  );
  serviceLocator.registerLazySingleton<RoutingRepository>(
    () => RoutingRepositoryImpl(serviceLocator<OrsRoutingRemote>()),
  );
  serviceLocator.registerLazySingleton<GeolocatorLocationRemote>(
    () => const GeolocatorLocationRemote(),
  );
  serviceLocator.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(serviceLocator<GeolocatorLocationRemote>()),
  );
  serviceLocator.registerFactory<MapCubit>(
    () => MapCubit(
      placeRepository: serviceLocator<PlaceRepository>(),
      routingRepository: serviceLocator<RoutingRepository>(),
      locationRepository: serviceLocator<LocationRepository>(),
    ),
  );

  serviceLocator.registerFactory<ThemeCubit>(() => ThemeCubit());

  // SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();
  serviceLocator.registerLazySingleton<SharedPreferences>(
    () => sharedPreferences,
  );
}
