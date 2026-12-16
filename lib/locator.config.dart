// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cchelper/core/di_module.dart' as _i477;
import 'package:cchelper/core/dio_client.dart' as _i823;
import 'package:cchelper/features/auth/data/datasources/auth_remote_datasource.dart'
    as _i592;
import 'package:cchelper/features/auth/data/repositories/auth_repository_impl.dart'
    as _i447;
import 'package:cchelper/features/auth/domain/repositories/auth_repository.dart'
    as _i117;
import 'package:cchelper/features/auth/domain/usecases/get_current_user_usecase.dart'
    as _i823;
import 'package:cchelper/features/auth/domain/usecases/sign_in_with_google_usecase.dart'
    as _i161;
import 'package:cchelper/features/auth/domain/usecases/sign_out_usecase.dart'
    as _i695;
import 'package:cchelper/features/auth/domain/usecases/watch_auth_state_usecase.dart'
    as _i361;
import 'package:cchelper/features/auth/presentation/bloc/auth_bloc.dart'
    as _i571;
import 'package:cchelper/features/post/data/datasource/post_local_datasource.dart'
    as _i108;
import 'package:cchelper/features/post/data/datasource/post_remote_datasource.dart'
    as _i514;
import 'package:cchelper/features/post/data/repositories/post_repository_impl.dart'
    as _i957;
import 'package:cchelper/features/post/domain/repository/post_repository.dart'
    as _i136;
import 'package:cchelper/features/post/domain/usecase/post_use_case.dart'
    as _i479;
import 'package:cchelper/features/post/presentation/post_bloc.dart' as _i1021;
import 'package:cchelper/features/users/data/datasource/user_local_datasource.dart'
    as _i726;
import 'package:cchelper/features/users/data/datasource/users_remote_datasource_impl.dart'
    as _i951;
import 'package:cchelper/features/users/data/repositories/user_repo_impl.dart'
    as _i193;
import 'package:cchelper/features/users/domain/repository/user_repository.dart'
    as _i331;
import 'package:cchelper/features/users/domain/usecases/user_use_case.dart'
    as _i791;
import 'package:cchelper/features/users/presentation/bloc/user_bloc.dart'
    as _i1002;
import 'package:cchelper/features/weekly_meal_planner/data/datasources/meal_remote_datasource.dart'
    as _i1017;
import 'package:cchelper/features/weekly_meal_planner/data/datasources/shared_plan_remote_datasource.dart'
    as _i300;
import 'package:cchelper/features/weekly_meal_planner/data/datasources/suggested_meal_remote_datasource.dart'
    as _i462;
import 'package:cchelper/features/weekly_meal_planner/data/repositories/meal_planner_repository_impl.dart'
    as _i419;
import 'package:cchelper/features/weekly_meal_planner/data/repositories/shared_plan_repository_impl.dart'
    as _i125;
import 'package:cchelper/features/weekly_meal_planner/domain/repositories/meal_planner_repository.dart'
    as _i658;
import 'package:cchelper/features/weekly_meal_planner/domain/repositories/shared_plan_repository.dart'
    as _i223;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/add_suggested_meal_to_plan_usecase.dart'
    as _i662;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/delete_meal_usecase.dart'
    as _i740;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/get_all_user_meals_usecase.dart'
    as _i677;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/get_suggested_meals_usecase.dart'
    as _i676;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/get_week_menu_usecase.dart'
    as _i389;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/shared_plan_usecases.dart'
    as _i414;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/update_meal_usecase.dart'
    as _i619;
import 'package:cchelper/features/weekly_meal_planner/domain/usecases/watch_week_menu_usecase.dart'
    as _i482;
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/meal_library_bloc.dart'
    as _i715;
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/shared_plans_bloc.dart'
    as _i503;
import 'package:cchelper/features/weekly_meal_planner/presentation/bloc/week_menu_bloc.dart'
    as _i138;
import 'package:cloud_firestore/cloud_firestore.dart' as _i974;
import 'package:dio/dio.dart' as _i361;
import 'package:firebase_auth/firebase_auth.dart' as _i59;
import 'package:get_it/get_it.dart' as _i174;
import 'package:google_sign_in/google_sign_in.dart' as _i116;
import 'package:injectable/injectable.dart' as _i526;
import 'package:sqflite/sqflite.dart' as _i779;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    gh.lazySingleton<_i361.Dio>(() => registerModule.dio);
    gh.lazySingleton<_i59.FirebaseAuth>(() => registerModule.firebaseAuth);
    gh.lazySingleton<_i116.GoogleSignIn>(() => registerModule.googleSignIn);
    gh.lazySingleton<_i974.FirebaseFirestore>(() => registerModule.firestore);
    gh.lazySingleton<_i823.DioClient>(() => _i823.DioClient());
    gh.lazySingleton<_i514.PostRemoteDatasource>(
      () => _i514.PostRemoteDatasourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i108.PostLocalDataSource>(
      () => _i108.PostLocalDataSource(gh<_i779.Database>()),
    );
    gh.lazySingleton<_i726.UserLocalDatasource>(
      () => _i726.UserLocalDatasource(gh<_i779.Database>()),
    );
    gh.lazySingleton<_i951.UsersRemoteDatasource>(
      () => _i951.UsersRemoteDatasourceImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i331.UserRepository>(
      () => _i193.UserRepoImpl(gh<_i951.UsersRemoteDatasource>()),
    );
    gh.lazySingleton<_i592.AuthRemoteDataSource>(
      () => _i592.AuthRemoteDataSourceImpl(
        gh<_i59.FirebaseAuth>(),
        gh<_i116.GoogleSignIn>(),
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i462.SuggestedMealRemoteDataSource>(
      () => _i462.SuggestedMealRemoteDataSourceImpl(
        gh<_i974.FirebaseFirestore>(),
      ),
    );
    gh.lazySingleton<_i791.UserUseCase>(
      () => _i791.UserUseCase(gh<_i331.UserRepository>()),
    );
    gh.lazySingleton<_i136.PostRepository>(
      () => _i957.PostRepositoryImpl(gh<_i514.PostRemoteDatasource>()),
    );
    gh.factory<_i1002.UserBloc>(() => _i1002.UserBloc(gh<_i791.UserUseCase>()));
    gh.lazySingleton<_i479.GetPostsUseCase>(
      () => _i479.GetPostsUseCase(gh<_i136.PostRepository>()),
    );
    gh.lazySingleton<_i117.AuthRepository>(
      () => _i447.AuthRepositoryImpl(gh<_i592.AuthRemoteDataSource>()),
    );
    gh.lazySingleton<_i1017.MealRemoteDataSource>(
      () => _i1017.MealRemoteDataSourceImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i117.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i300.SharedPlanRemoteDataSource>(
      () => _i300.SharedPlanRemoteDataSourceImpl(
        gh<_i974.FirebaseFirestore>(),
        gh<_i117.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i223.SharedPlanRepository>(
      () => _i125.SharedPlanRepositoryImpl(
        gh<_i300.SharedPlanRemoteDataSource>(),
      ),
    );
    gh.factory<_i1021.PostBloc>(
      () => _i1021.PostBloc(gh<_i479.GetPostsUseCase>()),
    );
    gh.lazySingleton<_i823.GetCurrentUser>(
      () => _i823.GetCurrentUser(gh<_i117.AuthRepository>()),
    );
    gh.lazySingleton<_i161.SignInWithGoogle>(
      () => _i161.SignInWithGoogle(gh<_i117.AuthRepository>()),
    );
    gh.lazySingleton<_i695.SignOut>(
      () => _i695.SignOut(gh<_i117.AuthRepository>()),
    );
    gh.lazySingleton<_i361.WatchAuthState>(
      () => _i361.WatchAuthState(gh<_i117.AuthRepository>()),
    );
    gh.lazySingleton<_i658.MealPlannerRepository>(
      () => _i419.MealPlannerRepositoryImpl(
        gh<_i1017.MealRemoteDataSource>(),
        gh<_i462.SuggestedMealRemoteDataSource>(),
      ),
    );
    gh.factory<_i571.AuthBloc>(
      () => _i571.AuthBloc(
        signInWithGoogle: gh<_i161.SignInWithGoogle>(),
        signOut: gh<_i695.SignOut>(),
        getCurrentUser: gh<_i823.GetCurrentUser>(),
        watchAuthState: gh<_i361.WatchAuthState>(),
      ),
    );
    gh.lazySingleton<_i414.GetActivePlanId>(
      () => _i414.GetActivePlanId(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.SetActivePlanId>(
      () => _i414.SetActivePlanId(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.WatchMySharedPlans>(
      () => _i414.WatchMySharedPlans(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.WatchPendingInvites>(
      () => _i414.WatchPendingInvites(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.CreateSharedPlan>(
      () => _i414.CreateSharedPlan(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.InviteMemberToPlan>(
      () => _i414.InviteMemberToPlan(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.AcceptPlanInvite>(
      () => _i414.AcceptPlanInvite(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.DeclinePlanInvite>(
      () => _i414.DeclinePlanInvite(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i414.LeaveSharedPlan>(
      () => _i414.LeaveSharedPlan(gh<_i223.SharedPlanRepository>()),
    );
    gh.lazySingleton<_i662.AddSuggestedMealToPlan>(
      () => _i662.AddSuggestedMealToPlan(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i740.DeleteMealUseCase>(
      () => _i740.DeleteMealUseCase(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i677.GetAllUserMeals>(
      () => _i677.GetAllUserMeals(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i676.GetSuggestedMeals>(
      () => _i676.GetSuggestedMeals(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i389.GetWeekMenuUseCase>(
      () => _i389.GetWeekMenuUseCase(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i619.UpdateMealUseCase>(
      () => _i619.UpdateMealUseCase(gh<_i658.MealPlannerRepository>()),
    );
    gh.lazySingleton<_i482.WatchWeekMenuUseCase>(
      () => _i482.WatchWeekMenuUseCase(gh<_i658.MealPlannerRepository>()),
    );
    gh.factory<_i715.MealLibraryBloc>(
      () => _i715.MealLibraryBloc(
        getAllUserMeals: gh<_i677.GetAllUserMeals>(),
        getSuggestedMeals: gh<_i676.GetSuggestedMeals>(),
        addSuggestedMealToPlan: gh<_i662.AddSuggestedMealToPlan>(),
        deleteMealUseCase: gh<_i740.DeleteMealUseCase>(),
      ),
    );
    gh.factory<_i138.WeekMenuBloc>(
      () => _i138.WeekMenuBloc(
        getWeekMenuUseCase: gh<_i389.GetWeekMenuUseCase>(),
        updateMealUseCase: gh<_i619.UpdateMealUseCase>(),
        deleteMealUseCase: gh<_i740.DeleteMealUseCase>(),
        watchWeekMenuUseCase: gh<_i482.WatchWeekMenuUseCase>(),
      ),
    );
    gh.factory<_i503.SharedPlansBloc>(
      () => _i503.SharedPlansBloc(
        getActivePlanId: gh<_i414.GetActivePlanId>(),
        setActivePlanId: gh<_i414.SetActivePlanId>(),
        watchMySharedPlans: gh<_i414.WatchMySharedPlans>(),
        watchPendingInvites: gh<_i414.WatchPendingInvites>(),
        createSharedPlan: gh<_i414.CreateSharedPlan>(),
        inviteMemberToPlan: gh<_i414.InviteMemberToPlan>(),
        acceptPlanInvite: gh<_i414.AcceptPlanInvite>(),
        declinePlanInvite: gh<_i414.DeclinePlanInvite>(),
        leaveSharedPlan: gh<_i414.LeaveSharedPlan>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i477.RegisterModule {}
