using AssignmentApi.DTOs;
using AssignmentApi.Models;

namespace AssignmentApi.Services;

public interface IJwtTokenService
{
    AuthResponse CreateToken(ApplicationUser user);
}
