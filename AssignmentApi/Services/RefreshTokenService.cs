using System.Security.Cryptography;
using System.Text;
using AssignmentApi.Configuration;
using AssignmentApi.Data;
using AssignmentApi.Models;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;

namespace AssignmentApi.Services;

public sealed class RefreshTokenService(
    ApplicationDbContext dbContext,
    IOptions<JwtSettings> options) : IRefreshTokenService
{
    private readonly JwtSettings _settings = options.Value;

    public async Task<RefreshTokenGrant> CreateAsync(
        ApplicationUser user,
        CancellationToken cancellationToken)
    {
        var now = DateTimeOffset.UtcNow;
        var rawToken = CreateRawToken();
        var expiresAt = now.AddDays(_settings.RefreshTokenDurationInDays);

        dbContext.RefreshTokens.Add(new RefreshToken
        {
            UserId = user.Id,
            TokenHash = HashToken(rawToken),
            CreatedAt = now,
            ExpiresAt = expiresAt
        });

        await dbContext.SaveChangesAsync(cancellationToken);

        return new RefreshTokenGrant(user, rawToken, expiresAt);
    }

    public async Task<RefreshTokenGrant?> RotateAsync(
        string token,
        CancellationToken cancellationToken)
    {
        var tokenHash = HashToken(token);
        var now = DateTimeOffset.UtcNow;

        await using var transaction =
            await dbContext.Database.BeginTransactionAsync(cancellationToken);

        var existingToken = await dbContext.RefreshTokens
            .Include(refreshToken => refreshToken.User)
            .SingleOrDefaultAsync(
                refreshToken => refreshToken.TokenHash == tokenHash,
                cancellationToken);

        if (existingToken is null
            || existingToken.RevokedAt.HasValue
            || existingToken.ExpiresAt <= now)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        var rawToken = CreateRawToken();
        var replacementHash = HashToken(rawToken);
        var expiresAt = now.AddDays(_settings.RefreshTokenDurationInDays);

        var claimed = await dbContext.RefreshTokens
            .Where(refreshToken =>
                refreshToken.Id == existingToken.Id
                && refreshToken.RevokedAt == null
                && refreshToken.ExpiresAt > now)
            .ExecuteUpdateAsync(
                updates => updates
                    .SetProperty(refreshToken => refreshToken.RevokedAt, now)
                    .SetProperty(
                        refreshToken => refreshToken.ReplacedByTokenHash,
                        replacementHash),
                cancellationToken);

        if (claimed != 1)
        {
            await transaction.RollbackAsync(cancellationToken);
            return null;
        }

        dbContext.RefreshTokens.Add(new RefreshToken
        {
            UserId = existingToken.UserId,
            TokenHash = replacementHash,
            CreatedAt = now,
            ExpiresAt = expiresAt
        });

        await dbContext.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new RefreshTokenGrant(existingToken.User, rawToken, expiresAt);
    }

    private static string CreateRawToken() =>
        Base64UrlEncoder.Encode(RandomNumberGenerator.GetBytes(64));

    private static string HashToken(string token) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
}
