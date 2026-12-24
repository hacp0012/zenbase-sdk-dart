import '../core/http_client.dart';
import '../core/zenbase_response.dart';
import '../models/sms_models.dart';

/// Module for transactional SMS Push and bulk marketing campaigns
/// (requires a server secret API key `zb_sec_...` and an approved Sender ID).
class SmsModule {
  final ZenbaseHttpClient _http;

  /// Creates an [SmsModule].
  SmsModule(this._http);

  /// Sends a personalized SMS immediately (or queues a campaign when targeting exceeds `sync_batch_max`).
  Future<ZenbaseResponse<Map<String, dynamic>>> send({
    required ZenbaseSmsTarget to,
    required String message,
    String purpose = 'transactional',
    bool autoSanitizeGsm = true,
    bool allowMultiSegment = false,
    String? campaignName,
    String? scheduledAt,
  }) {
    return _http.request<Map<String, dynamic>>(
      'POST',
      '/sms/send',
      body: {
        'to': to.toJson(),
        'message': message,
        'purpose': purpose,
        'auto_sanitize_gsm': autoSanitizeGsm,
        'allow_multi_segment': allowMultiSegment,
        if (campaignName != null) 'campaign_name': campaignName,
        if (scheduledAt != null) 'scheduled_at': scheduledAt,
      },
      parser: (raw) => Map<String, dynamic>.from(raw as Map),
    );
  }

  /// Creates and queues an asynchronous bulk SMS campaign (or estimates cost with [dryRun]).
  Future<ZenbaseResponse<Map<String, dynamic>>> createCampaign({
    required String name,
    required ZenbaseSmsTarget to,
    required String message,
    String purpose = 'marketing',
    bool autoSanitizeGsm = true,
    bool allowMultiSegment = false,
    String? scheduledAt,
    bool dryRun = false,
  }) {
    return _http.request<Map<String, dynamic>>(
      'POST',
      '/sms/campaigns',
      body: {
        'name': name,
        'to': to.toJson(),
        'message': message,
        'purpose': purpose,
        'auto_sanitize_gsm': autoSanitizeGsm,
        'allow_multi_segment': allowMultiSegment,
        if (scheduledAt != null) 'scheduled_at': scheduledAt,
        'dry_run': dryRun,
      },
      parser: (raw) => Map<String, dynamic>.from(raw as Map),
    );
  }

  /// Lists SMS campaigns for this application.
  Future<ZenbaseResponse<List<ZenbaseSmsCampaign>>> listCampaigns({
    int page = 1,
    int perPage = 20,
  }) {
    return _http.request<List<ZenbaseSmsCampaign>>(
      'GET',
      '/sms/campaigns',
      query: {
        'page': page,
        'per_page': perPage,
      },
      parser: (raw) {
        final list = raw as List<dynamic>;
        return list
            .map((e) =>
                ZenbaseSmsCampaign.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      },
    );
  }

  /// Fetches the status and counters for a single campaign.
  Future<ZenbaseResponse<ZenbaseSmsCampaign>> getCampaign(String campaignId) {
    return _http.request<ZenbaseSmsCampaign>(
      'GET',
      '/sms/campaigns/${Uri.encodeComponent(campaignId)}',
      parser: (raw) =>
          ZenbaseSmsCampaign.fromJson(Map<String, dynamic>.from(raw as Map)),
    );
  }

  /// Cancels a queued or running SMS campaign.
  Future<ZenbaseResponse<ZenbaseSmsCampaign>> cancelCampaign(
      String campaignId) {
    return _http.request<ZenbaseSmsCampaign>(
      'POST',
      '/sms/campaigns/${Uri.encodeComponent(campaignId)}/cancel',
      parser: (raw) =>
          ZenbaseSmsCampaign.fromJson(Map<String, dynamic>.from(raw as Map)),
    );
  }

  /// Lists opted-out / suppressed phone numbers for this application.
  Future<ZenbaseResponse<List<ZenbaseSmsSuppression>>> listSuppressions() {
    return _http.request<List<ZenbaseSmsSuppression>>(
      'GET',
      '/sms/suppressions',
      parser: (raw) {
        final list = raw as List<dynamic>;
        return list
            .map((e) => ZenbaseSmsSuppression.fromJson(
                Map<String, dynamic>.from(e as Map)))
            .toList();
      },
    );
  }

  /// Adds a phone number to the marketing opt-out suppression list.
  Future<ZenbaseResponse<ZenbaseSmsSuppression>> addSuppression(
    String phone, {
    String? reason,
  }) {
    return _http.request<ZenbaseSmsSuppression>(
      'POST',
      '/sms/suppressions',
      body: {
        'phone': phone,
        if (reason != null) 'reason': reason,
      },
      parser: (raw) =>
          ZenbaseSmsSuppression.fromJson(Map<String, dynamic>.from(raw as Map)),
    );
  }

  /// Removes a phone number from the marketing opt-out suppression list.
  Future<ZenbaseResponse<bool>> removeSuppression(String phone) {
    return _http.request<bool>(
      'DELETE',
      '/sms/suppressions/${Uri.encodeComponent(phone)}',
      parser: (raw) => raw is Map && raw['deleted'] == true,
    );
  }
}
