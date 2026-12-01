namespace AssignmentApi.DTOs;

public sealed record AuthResponse(
    string Message,
    string AccessToken,
    string RefreshToken,
    string Email,
    DateTimeOffset ExpiresAt,
    DateTimeOffset RefreshTokenExpiresAt);
