import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/datasource/api/local_fcm_data_source.dart';
import '../../data/local/datasource/impl/local_fcm_data_source_impl.dart';
import '../../data/remote/datasource/api/alarm/alarm_data_source.dart';
import '../../data/remote/datasource/impl/alarm/alarm_data_source_impl.dart';
import '../../data/remote/service/alarm_service.dart';
import '../../data/repository/api/alarm/alarm_repository.dart';
import '../../data/repository/impl/alarm/alarm_repository_impl.dart';
import '../network/network_riverpod.dart';
import 'firebase_messaging_manager.dart';

final firebaseMessagingManagerProvider = Provider(
  (_) => const FirebaseMessagingManager(),
);

final localFcmDataSourceProvider = Provider<LocalFcmDataSource>(
  (ref) => LocalFcmDataSourceImpl(ref.read(secureStorageProvider)),
);

final _alarmServiceProvider = Provider(
  (ref) => AlarmService(ref.read(dioProvider)),
);

final _alarmDataSourceProvider = Provider<AlarmDataSource>(
  (ref) => AlarmDataSourceImpl(ref.read(_alarmServiceProvider)),
);

final alarmRepositoryProvider = Provider<AlarmRepository>(
  (ref) => AlarmRepositoryImpl(
    ref.read(_alarmDataSourceProvider),
    ref.read(firebaseMessagingManagerProvider),
    ref.read(localFcmDataSourceProvider),
  ),
);
