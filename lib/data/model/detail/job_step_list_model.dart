import 'job_step_model.dart';

/// 전형 단계 진행 상태 목록과 처음 선택할 전형.
class JobStepListModel {
  const JobStepListModel({this.steps = const [], this.defaultSelectedStageId});

  final List<JobStepModel> steps;

  /// 서버가 정한 처음 선택 전형(현재 진행 중인 전형). 없으면 null.
  final int? defaultSelectedStageId;
}
