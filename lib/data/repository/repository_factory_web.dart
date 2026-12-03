import 'app_repository.dart';
import 'web_repository.dart';

AppRepository createPlatformRepository() {
  return WebRepository();
}
