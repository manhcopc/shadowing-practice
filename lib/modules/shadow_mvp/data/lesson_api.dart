import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'lesson_api.g.dart';

class LessonResponse {
  const LessonResponse(this.data);
  final dynamic data;
  factory LessonResponse.fromJson(Map<String, dynamic> json) =>
      LessonResponse(json['data']);
}

@RestApi()
abstract class LessonApi {
  factory LessonApi(Dio dio, {String? baseUrl}) = _LessonApi;
  @GET('/v1/shadowing/topics')
  Future<LessonResponse> topics();
  @GET('/v1/shadowing/passages')
  Future<LessonResponse> passages();
  @GET('/v1/shadowing/passages/{id}')
  Future<LessonResponse> passage(@Path('id') String id);
}
