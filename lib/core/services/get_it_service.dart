import 'package:get_it/get_it.dart';

class GetItService {
  static late GetIt getIt;

  static void init() {
    getIt = GetIt.instance;
  }
}
