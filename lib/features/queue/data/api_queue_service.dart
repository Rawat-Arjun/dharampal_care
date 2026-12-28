import 'package:dharampal_care/core/network/api_client.dart';
import 'package:dharampal_care/core/network/api_exception.dart';
import 'package:dharampal_care/features/queue/domain/queue_entry.dart';
import 'package:dharampal_care/features/queue/domain/queue_service.dart';

/// Queue service backed by the Dharampal Hospital patient queue APIs through
/// the shared authenticated [ApiClient].
class ApiQueueService implements QueueService {
  const ApiQueueService(this._apiClient);

  static const String _queuePath = '/queue';
  static const String _myQueuePath = '$_queuePath/me';

  final ApiClient _apiClient;

  @override
  Future<List<QueueEntry>> listMyActiveQueueEntries() async {
    try {
      final Object? response = await _apiClient.get(_myQueuePath);
      return _parseQueueEntriesResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw QueueException(QueueErrorCode.invalidResponse, cause: error);
    }
  }

  @override
  Future<QueueStatusView> getMyQueueStatus(String queueEntryId) async {
    try {
      final Object? response = await _apiClient.get(
        '$_queuePath/${Uri.encodeComponent(queueEntryId)}/status',
      );
      return _parseQueueStatusResponse(response);
    } on ApiException catch (error) {
      throw _mapApiException(error);
    } on FormatException catch (error) {
      throw QueueException(QueueErrorCode.invalidResponse, cause: error);
    }
  }

  List<QueueEntry> _parseQueueEntriesResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected queue list response.');
    }
    final Object? rawEntries = response['queueEntries'];
    if (rawEntries is! List<dynamic>) {
      throw const FormatException('Queue list payload is missing.');
    }
    return List<QueueEntry>.unmodifiable(
      rawEntries.map((Object? rawEntry) {
        if (rawEntry is! Map<String, dynamic>) {
          throw const FormatException('Queue entry must be an object.');
        }
        return QueueEntry.fromJson(rawEntry);
      }),
    );
  }

  QueueStatusView _parseQueueStatusResponse(Object? response) {
    if (response is! Map<String, dynamic> || response['status'] != 'ok') {
      throw const FormatException('Unexpected queue status response.');
    }
    return QueueStatusView.fromJson(response);
  }

  QueueException _mapApiException(ApiException error) {
    final QueueErrorCode code = switch (error.code) {
      ApiErrorCode.configuration => QueueErrorCode.backendNotConfigured,
      ApiErrorCode.unauthorized => QueueErrorCode.unauthorized,
      ApiErrorCode.forbidden => QueueErrorCode.forbidden,
      ApiErrorCode.notFound => QueueErrorCode.notFound,
      ApiErrorCode.validation => QueueErrorCode.validation,
      ApiErrorCode.network || ApiErrorCode.timeout => QueueErrorCode.network,
      ApiErrorCode.server => QueueErrorCode.server,
      ApiErrorCode.invalidResponse => QueueErrorCode.invalidResponse,
      ApiErrorCode.unknown => QueueErrorCode.unknown,
    };
    return QueueException(code, cause: error);
  }
}
