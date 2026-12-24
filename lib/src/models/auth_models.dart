/// End-user stored in the application's isolated `auth_users` SQLite table.
class ZenbaseUser {
  /// User UUID.
  final String id;

  /// Optional display name.
  final String? name;

  /// User email address (may be `null` for phone-only SMS OTP accounts).
  final String? email;

  /// Normalized E.164 phone number (e.g. `+243823783066`), when set.
  final String? phone;

  /// ISO-8601 timestamp of the first successful SMS OTP verification.
  final String? phoneVerifiedAt;

  /// Authentication method (`'password'`, `'otp'`, or `'otp_sms'`).
  final String authMethod;

  /// Whether the user account has been blocked by the app owner.
  final bool isBlocked;

  /// ISO-8601 creation timestamp.
  final String? createdAt;

  /// ISO-8601 last update timestamp.
  final String? updatedAt;

  /// Creates a [ZenbaseUser].
  const ZenbaseUser({
    required this.id,
    this.name,
    this.email,
    this.phone,
    this.phoneVerifiedAt,
    required this.authMethod,
    required this.isBlocked,
    this.createdAt,
    this.updatedAt,
  });

  /// Parses a [ZenbaseUser] from JSON.
  factory ZenbaseUser.fromJson(Map<String, dynamic> json) {
    return ZenbaseUser(
      id: (json['id'] ?? '').toString(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      phoneVerifiedAt: json['phone_verified_at'] as String?,
      authMethod: (json['auth_method'] ?? 'password').toString(),
      isBlocked: json['is_blocked'] == true || json['is_blocked'] == 1,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  /// Serializes this user to JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        if (phone != null) 'phone': phone,
        if (phoneVerifiedAt != null) 'phone_verified_at': phoneVerifiedAt,
        'auth_method': authMethod,
        'is_blocked': isBlocked,
        if (createdAt != null) 'created_at': createdAt,
        if (updatedAt != null) 'updated_at': updatedAt,
      };
}

/// Lifecycle events emitted on [AuthModule.onAuthStateChange].
enum ZenbaseAuthEvent {
  /// Triggered after a successful `signUp()`.
  signedUp,

  /// Triggered after a successful `signInWithPassword()` or `verifyOtp()`.
  signedIn,

  /// Triggered after `signOut()` or `clearSession()`.
  signedOut,

  /// Triggered after `setToken()` or `restoreSession()`.
  tokenChanged,

  /// Triggered after `getUser()` or `updatePassword()` refreshes user data.
  userUpdated,
}

/// Event payload emitted whenever authentication state changes.
class ZenbaseAuthStateChange {
  /// Event kind.
  final ZenbaseAuthEvent event;

  /// Current cached user, or `null` when signed out.
  final ZenbaseUser? user;

  /// Current active Bearer token, or `null` when signed out.
  final String? token;

  /// Creates a [ZenbaseAuthStateChange].
  const ZenbaseAuthStateChange({
    required this.event,
    this.user,
    this.token,
  });
}

/// Result returned by `signUp`, `signInWithPassword`, `signIn`, and `verifyOtp`.
class ZenbaseAuthSession {
  /// Authenticated user profile when successful, or `null` on failure.
  final ZenbaseUser? user;

  /// Active Bearer token (`zb_token_...`) when successful, or `null` on failure.
  final String? token;

  /// Error message if authentication failed, or `null` on success.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseAuthSession].
  const ZenbaseAuthSession({
    this.user,
    this.token,
    this.error,
    this.statusCode,
  });

  /// Whether authentication succeeded and produced a token.
  bool get isAuthenticated =>
      error == null && token != null && token!.isNotEmpty;

  /// Whether authentication failed.
  bool get hasError => error != null;
}

/// Result returned by `sendOtp`.
class ZenbaseOtpDispatchResult {
  /// Target email address that received the 6-digit OTP code.
  final String? email;

  /// ISO-8601 expiration timestamp of the OTP code (valid for 10 minutes).
  final String? expiresAt;

  /// Error message on failure, or `null` on success.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseOtpDispatchResult].
  const ZenbaseOtpDispatchResult({
    this.email,
    this.expiresAt,
    this.error,
    this.statusCode,
  });

  /// Whether the OTP email was dispatched without error.
  bool get isSuccess => error == null;
}

/// Result returned by `sendSmsOtp`.
class ZenbaseSmsOtpDispatchResult {
  /// Normalized E.164 target phone number.
  final String? phone;

  /// ISO-8601 expiration timestamp of the OTP code.
  final String? expiresAt;

  /// Length of the generated numeric OTP code.
  final int? codeLength;

  /// Minimum wait time in seconds before requesting a new code.
  final int? resendAfterSeconds;

  /// Effective Sender ID used for delivery.
  final String? senderId;

  /// SMS encoding (`GSM-7` or `UCS-2`).
  final String? encoding;

  /// Number of billed SMS segments.
  final int? segments;

  /// Credits charged from the app owner's balance.
  final int? creditsCharged;

  /// Error message on failure, or `null` on success.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseSmsOtpDispatchResult].
  const ZenbaseSmsOtpDispatchResult({
    this.phone,
    this.expiresAt,
    this.codeLength,
    this.resendAfterSeconds,
    this.senderId,
    this.encoding,
    this.segments,
    this.creditsCharged,
    this.error,
    this.statusCode,
  });

  /// Whether the SMS OTP was dispatched without error.
  bool get isSuccess => error == null;
}

/// Result returned by `forgotPassword`.
class ZenbaseForgotPasswordResult {
  /// Whether the reset email workflow was accepted.
  final bool sent;

  /// Validity duration in minutes (typically 15).
  final int? expiresInMinutes;

  /// Error message on failure, or `null` on success.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseForgotPasswordResult].
  const ZenbaseForgotPasswordResult({
    this.sent = false,
    this.expiresInMinutes,
    this.error,
    this.statusCode,
  });

  /// Whether the request succeeded without error.
  bool get isSuccess => error == null && sent;
}

/// Result returned by `verifyPasswordReset`.
class ZenbaseVerifyPasswordResetResult {
  /// Whether the provided reset code or token is currently valid.
  final bool valid;

  /// Email address associated with the valid reset code/token.
  final String? email;

  /// ISO-8601 expiration timestamp.
  final String? expiresAt;

  /// Error message on failure, or `null` when valid.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseVerifyPasswordResetResult].
  const ZenbaseVerifyPasswordResetResult({
    this.valid = false,
    this.email,
    this.expiresAt,
    this.error,
    this.statusCode,
  });

  /// Whether the reset code or token is valid.
  bool get isValid => error == null && valid;
}

/// Result returned by `resetPassword`.
class ZenbaseResetPasswordResult {
  /// Whether the password was successfully reset.
  final bool reset;

  /// Updated user profile when reset succeeded.
  final ZenbaseUser? user;

  /// Fresh Bearer session token when `signIn` is `true`, otherwise `null`.
  final String? token;

  /// Error message on failure, or `null` on success.
  final String? error;

  /// Optional HTTP status code.
  final int? statusCode;

  /// Creates a [ZenbaseResetPasswordResult].
  const ZenbaseResetPasswordResult({
    this.reset = false,
    this.user,
    this.token,
    this.error,
    this.statusCode,
  });

  /// Whether the password reset completed without error.
  bool get isSuccess => error == null && reset;

  /// Whether a fresh authenticated session was also opened.
  bool get isAuthenticated =>
      isSuccess && token != null && token!.isNotEmpty;
}
