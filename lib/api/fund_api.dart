import 'api_client.dart';
import 'models.dart';

class FundApi {
  const FundApi(this._client);

  final ApiClient _client;

  Future<ResultPage<Fund>> funds(int page) async {
    final data = await _client.getJson(
      '/api/v1/funds/',
      query: {'page': page.toString()},
      auth: false,
    );
    return ResultPage.fromJson(data, Fund.fromJson);
  }

  Future<ResultPage<Subscription>> subscriptions(int page) async {
    final data = await _client.getJson(
      '/api/v1/subscriptions/',
      query: {'page': page.toString()},
    );
    return ResultPage.fromJson(data, Subscription.fromJson);
  }
}
