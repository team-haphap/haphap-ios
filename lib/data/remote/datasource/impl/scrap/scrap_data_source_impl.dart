import '../../../dto/base_response.dart';
import '../../../dto/scrap/scrap_dto.dart';
import '../../../service/scrap_service.dart';
import '../../api/scrap/scrap_data_source.dart';

class ScrapDataSourceImpl implements ScrapDataSource {
  const ScrapDataSourceImpl(this._service);

  final ScrapService _service;

  @override
  Future<BaseResponse<List<ScrapItemResponseDto>>> getScraps() =>
      _service.getScraps();

  @override
  Future<BaseResponse<ScrapResponseDto>> postScrap(int postingId) =>
      _service.postScrap(postingId);

  @override
  Future<BaseResponse<ScrapResponseDto>> deleteScrap(int postingId) =>
      _service.deleteScrap(postingId);
}
