import '../../../dto/base_response.dart';
import '../../../dto/scrap/scrap_dto.dart';

abstract class ScrapDataSource {
  Future<BaseResponse<List<ScrapItemResponseDto>>> getScraps();

  Future<BaseResponse<ScrapResponseDto>> postScrap(int postingId);

  Future<BaseResponse<ScrapResponseDto>> deleteScrap(int postingId);
}
