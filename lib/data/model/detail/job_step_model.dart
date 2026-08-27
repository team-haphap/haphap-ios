import '../../../presentation/jobdetail/type/job_step_status.dart';

/// Android `JobStepModel.kt`에 대응.
class JobStepModel {
  const JobStepModel({
    required this.stageId,
    required this.number,
    required this.stageName,
    required this.status,
  });

  final int stageId;
  final int number;
  final String stageName;
  final JobStepStatus status;
}
