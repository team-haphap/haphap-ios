import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_riverpod.dart';
import '../../data/remote/datasource/api/joblist/job_list_data_source.dart';
import '../../data/remote/datasource/impl/joblist/job_list_data_source_impl.dart';
import '../../data/remote/service/job_list_service.dart';
import '../../data/repository/api/joblist/job_list_repository.dart';
import '../../data/repository/impl/joblist/job_list_repository_impl.dart';
import 'job_list_notifier.dart';

final _jobListServiceProvider = Provider(
  (ref) => JobListService(ref.read(dioProvider)),
);

final _jobListDataSourceProvider = Provider<JobListDataSource>(
  (ref) => JobListDataSourceImpl(ref.read(_jobListServiceProvider)),
);

final jobListRepositoryProvider = Provider<JobListRepository>(
  (ref) => JobListRepositoryImpl(ref.read(_jobListDataSourceProvider)),
);

final jobListProvider =
    NotifierProvider.autoDispose<JobListNotifier, JobListState>(
      JobListNotifier.new,
    );
