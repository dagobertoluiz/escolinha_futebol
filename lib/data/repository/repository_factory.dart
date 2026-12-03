import 'app_repository.dart';
import 'repository_factory_web.dart'
    if (dart.library.io) 'repository_factory_io.dart';

AppRepository createAppRepository() => createPlatformRepository();
