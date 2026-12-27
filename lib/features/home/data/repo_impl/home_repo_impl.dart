import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:elbalad_app/core/app/utils/app_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:elbalad_app/core/app/failure/app_failure.dart';
import 'package:elbalad_app/core/app/model/service_provider_model.dart';
import 'package:elbalad_app/core/app/constant/data/app_list.dart';
import 'package:elbalad_app/core/services/home_service.dart';
import 'package:elbalad_app/features/home/domin/repo/home_repo.dart';

class HomeRepoImpl implements HomeRepo {
  final HomeService herfaService;
  HomeRepoImpl({required this.herfaService});

  @override
  Future<Either<AppFailure, List<ServiceProviderModel>>> getHomeData({
    required Sector sector,
    required String category,
  }) async {
    if (!await AppFunctions.hasInternetConnection()) {
      return const Left(
        AppFailure(message: 'لا يوجد اتصال بالإنترنت', isNoInternet: true),
      );
    }
    try {
      final list = await herfaService.getCategoryList(
        role: AccountType.provider,
        category: category,
        sector: sector,
      );
      return Right(list);
    } on FirebaseException catch (e) {
      return Left(AppFailure.fromCode(e.code));
    } catch (e) {
      return Left(AppFailure(message: e.toString()));
    }
  }
}
