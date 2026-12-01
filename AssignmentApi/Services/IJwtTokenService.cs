using AssignmentApi.DTOs;
using AssignmentApi.Models;

namespace AssignmentApi.Services;

public interface IJwtTokenService
{
    AccessToken CreateToken(ApplicationUser user);
}

public sealed record AccessToken(string Value, DateTimeOffset ExpiresAt);
