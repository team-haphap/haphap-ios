import '../../../presentation/jobdetail/type/job_step_report_type.dart';

/// Android `JobStepReportModel.kt`에 대응.
class JobStepReportModel {
  const JobStepReportModel({
    required this.id,
    required this.time,
    required this.nickName,
    required this.result,
    required this.stage,
  });

  final int id;

  /// "HH:mm" 형식. 파싱 실패 시 빈 문자열.
  final String time;
  final String nickName;
  final JobStepReportType result;
  final String stage;
}
