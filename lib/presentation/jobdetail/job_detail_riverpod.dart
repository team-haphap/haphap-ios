import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/network_riverpod.dart';
import '../../data/remote/datasource/api/detail/job_detail_data_source.dart';
import '../../data/remote/datasource/impl/detail/job_detail_data_source_impl.dart';
import '../../data/remote/service/job_detail_service.dart';
import '../../data/remote/service/view_count_service.dart';
import '../../data/repository/api/detail/job_detail_repository.dart';
import '../../data/repository/api/viewcount/view_count_repository.dart';
import '../../data/repository/impl/detail/job_detail_repository_impl.dart';
import '../../data/repository/impl/viewcount/view_count_repository_impl.dart';
import 'job_detail_notifier.dart';

final _jobDetailServiceProvider = Provider(
  (ref) => JobDetailService(ref.read(dioProvider)),
);

final _jobDetailDataSourceProvider = Provider<JobDetailDataSource>(
  (ref) => JobDetailDataSourceImpl(ref.read(_jobDetailServiceProvider)),
);

final jobDetailRepositoryProvider = Provider<JobDetailRepository>(
  (ref) => JobDetailRepositoryImpl(ref.read(_jobDetailDataSourceProvider)),
);

final _viewCountServiceProvider = Provider(
  (ref) => ViewCountService(ref.read(dioProvider)),
);

final viewCountRepositoryProvider = Provider<ViewCountRepository>(
  (ref) => ViewCountRepositoryImpl(ref.read(_viewCountServiceProvider)),
);

final jobDetailProvider =
    NotifierProvider.family<JobDetailNotifier, JobDetailState, int>(
      JobDetailNotifier.new,
    );
