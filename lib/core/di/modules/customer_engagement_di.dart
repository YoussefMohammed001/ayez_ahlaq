import '../../../features/customer/favorites/presentation/manager/add_by_invite_code_cubit.dart';
import '../../../features/customer/loyalty/domain/services/loyalty_refresh_source.dart';
import '../../../features/customer/loyalty/presentation/services/booking_loyalty_refresh.dart';
import '../../routes/scoped_cubits/customer_scoped_cubits.dart';
import '../../../features/customer/loyalty/data/apis/customer_loyalty_api.dart';
import '../../../features/customer/loyalty/data/repos/loyalty_repo.dart';
import '../../../features/customer/loyalty/domain/repos/i_loyalty_repo.dart';
import '../../../features/customer/loyalty/domain/use_cases/get_loyalty_cards_use_case.dart';
import '../../../features/customer/loyalty/domain/use_cases/get_shop_loyalty_use_case.dart';
import '../../../features/customer/loyalty/presentation/manager/loyalty_cards_cubit.dart';
import '../../../features/customer/loyalty/presentation/manager/shop_loyalty_cubit.dart';
import '../../../features/customer/favorites/data/apis/customer_favorites_api.dart';
import '../../../features/customer/favorites/data/repos/customer_favorites_repo.dart';
import '../../../features/customer/favorites/domain/repos/i_customer_favorites_repo.dart';
import '../../../features/customer/favorites/domain/use_cases/add_favorite_use_case.dart';
import '../../../features/customer/favorites/domain/use_cases/add_favorite_via_invite_use_case.dart';
import '../../../features/customer/favorites/domain/use_cases/get_favorites_use_case.dart';
import '../../../features/customer/favorites/domain/use_cases/get_invite_preview_use_case.dart';
import '../../../features/customer/favorites/domain/use_cases/remove_favorite_use_case.dart';
import '../../../features/customer/favorites/presentation/manager/favorites_cubit.dart';
import '../../../features/customer/favorites/presentation/manager/invite_preview_cubit.dart';
import '../../../features/customer/ratings/data/apis/customer_ratings_api.dart';
import '../../../features/customer/ratings/data/repos/customer_ratings_repo.dart';
import '../../../features/customer/ratings/domain/repos/i_customer_ratings_repo.dart';
import '../../../features/customer/ratings/domain/use_cases/get_customer_ratings_use_case.dart';
import '../../../features/customer/ratings/domain/use_cases/get_pending_visit_rating_use_case.dart';
import '../../../features/customer/ratings/domain/use_cases/submit_visit_rating_use_case.dart';
import '../../../features/customer/ratings/presentation/manager/pending_visit_rating_cubit.dart';
import '../../../features/customer/ratings/presentation/manager/customer_ratings_cubit.dart';
import '../sl.dart';

void registerCustomerFavorites() {
  sl.registerLazySingleton(() => CustomerFavoritesApi(sl()));
  sl.registerLazySingleton<ICustomerFavoritesRepo>(
    () => CustomerFavoritesRepo(sl()),
  );
  sl.registerLazySingleton(() => GetFavoritesUseCase(sl()));
  sl.registerLazySingleton(() => AddFavoriteUseCase(sl()));
  sl.registerLazySingleton(() => RemoveFavoriteUseCase(sl()));
  sl.registerLazySingleton(() => AddFavoriteViaInviteUseCase(sl()));
  sl.registerLazySingleton(() => GetInvitePreviewUseCase(sl()));
  sl.registerFactory(() => FavoritesCubit(sl(), sl()));
  sl.registerFactory(() => InvitePreviewCubit(sl(), sl(), sl()));
  sl.registerFactory(() => AddByInviteCodeCubit(sl()));
}

void registerCustomerRatings() {
  sl.registerLazySingleton(() => CustomerRatingsApi(sl()));
  sl.registerLazySingleton<ICustomerRatingsRepo>(
    () => CustomerRatingsRepo(sl()),
  );
  sl.registerLazySingleton(() => GetCustomerRatingsUseCase(sl()));
  sl.registerLazySingleton(() => GetPendingVisitRatingUseCase(sl()));
  sl.registerLazySingleton(() => SubmitVisitRatingUseCase(sl()));
  sl.registerFactory(() => PendingVisitRatingCubit(sl(), sl()));
  sl.registerFactory(() => CustomerRatingsCubit(sl()));
}

void registerCustomerLoyalty() {
  sl.registerLazySingleton(() => CustomerLoyaltyApi(sl()));
  sl.registerLazySingleton<ILoyaltyRepo>(() => LoyaltyRepo(sl()));
  sl.registerLazySingleton(() => GetLoyaltyCardsUseCase(sl()));
  sl.registerLazySingleton(() => GetShopLoyaltyUseCase(sl()));
  sl.registerFactory<LoyaltyRefreshSource>(
    () => BookingLoyaltyRefresh(myBookingsCubit),
  );
  sl.registerFactory(() => LoyaltyCardsCubit(sl(), sl()));
  sl.registerFactory(() => ShopLoyaltyCubit(sl(), sl()));
}
