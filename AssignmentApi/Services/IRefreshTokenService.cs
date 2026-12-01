using AssignmentApi.Models;

namespace AssignmentApi.Services;

public interface IRefreshTokenService
{
    Task<RefreshTokenGrant> CreateAsync(
        ApplicationUser user,
        CancellationToken cancellationToken);

    Task<RefreshTokenGrant?> RotateAsync(
        string token,
        CancellationToken cancellationToken);
}

public sealed record RefreshTokenGrant(
    ApplicationUser User,
    string Token,
    DateTimeOffset ExpiresAt);
