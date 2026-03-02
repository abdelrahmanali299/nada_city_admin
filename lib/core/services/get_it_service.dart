import 'package:get_it/get_it.dart';
import 'package:reelstate/core/services/cloudinary_service.dart';
import 'package:reelstate/core/services/firebase_service.dart';
import 'package:reelstate/core/services/firestore_services.dart';
import 'package:reelstate/features/chat/data/repos/chat_repo.dart';
import 'package:reelstate/features/chat/data/repos/chat_repo_impl.dart';
import 'package:reelstate/features/fav/data/repos/fav_repo_impl.dart';

import 'package:reelstate/features/home/data/repos/home_repo.dart';
import 'package:reelstate/features/home/data/repos/home_repo_impl.dart';
import 'package:reelstate/features/profile/data/repos/profile_repo.dart';
import 'package:reelstate/features/profile/data/repos/profile_repo_impl.dart';
import 'package:reelstate/features/tshtibat/data/repo/tshtibat_repo.dart';
import 'package:reelstate/features/tshtibat/data/repo/tshtibat_repo_impl.dart';
import 'package:reelstate/features/upload_realestate_request/data/repos/upload_realestate_request_repo.dart';
import 'package:reelstate/features/upload_realestate_request/data/repos/upload_realestate_request_repo_impl.dart';

class GetItService {
  static late GetIt getIt;

  static void init() {
    getIt = GetIt.instance;

    getIt.registerSingleton<FirestoreService>(FirestoreService());
    getIt.registerSingleton<FirebaseService>(FirebaseService());
    getIt.registerSingleton<HomeRepo>(
      HomeRepoImpl(fireStoreService: getIt<FirestoreService>()),
    );
    getIt.registerSingleton(
      FavRepoImpl(firestoreService: getIt<FirestoreService>()),
    );
    getIt.registerSingleton<ProfileRepo>(
      ProfileRepoImpl(
        getIt<FirebaseService>(),
        firestoreService: getIt<FirestoreService>(),
      ),
    );
    getIt.registerSingleton<CloudinaryService>(CloudinaryService());
    getIt.registerSingleton<UploadRealestateRequestRepo>(
      UploadRealestateRequestRepoImpl(
        firestoreService: getIt<FirestoreService>(),
        cloudinaryService: getIt<CloudinaryService>(),
      ),
    );
    getIt.registerSingleton<ChatRepo>(
      ChatRepoImpl(
        firestoreService: getIt<FirestoreService>(),
        cloudinaryService: getIt<CloudinaryService>(),
      ),
    );
    getIt.registerSingleton<TshtibatRepo>(
      TshtibatRepoImpl(fireStoreService: getIt<FirestoreService>()),
    );
  }
}
