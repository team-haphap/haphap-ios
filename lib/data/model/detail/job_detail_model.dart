import 'job_participant_model.dart';
import 'job_step_report_model.dart';
import 'job_title_model.dart';

/// Android `JobDetailModel.kt`에 대응.
class JobDetailModel {
  const JobDetailModel({
    this.titleInfo = const JobTitleModel(),
    this.bannerImageUrl = '',
    this.participant = const JobParticipantModel(),
    this.reports = const [],
    required this.alarmEnabled,
    this.isScrapped = false,
  });

  final JobTitleModel titleInfo;
  final String bannerImageUrl;
  final JobParticipantModel participant;
  final List<JobStepReportModel> reports;
  final bool alarmEnabled;
  final bool isScrapped;
}
