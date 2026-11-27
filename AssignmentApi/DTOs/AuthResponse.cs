namespace AssignmentApi.DTOs;

public sealed record AuthResponse(string Message, string Token, DateTime ExpiresAt);
