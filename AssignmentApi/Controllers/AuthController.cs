using AssignmentApi.DTOs;
using AssignmentApi.Models;
using AssignmentApi.Services;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;

namespace AssignmentApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public sealed class AuthController(
    UserManager<ApplicationUser> userManager,
    SignInManager<ApplicationUser> signInManager,
    IJwtTokenService tokenService,
    IRefreshTokenService refreshTokenService) : ControllerBase
{
    [HttpPost("register")]
    [ProducesResponseType(typeof(AuthResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(IdentityError[]), StatusCodes.Status400BadRequest)]
    public async Task<ActionResult<AuthResponse>> Register(
        RegisterRequest request,
        CancellationToken cancellationToken)
    {
        var user = new ApplicationUser
        {
            UserName = request.Email.Trim(),
            Email = request.Email.Trim(),
            FullName = request.FullName.Trim()
        };

        var result = await userManager.CreateAsync(user, request.Password);
        if (!result.Succeeded)
        {
            return BadRequest(result.Errors);
        }

        return StatusCode(
            StatusCodes.Status201Created,
            await CreateAuthResponseAsync(user, cancellationToken));
    }

    [HttpPost("login")]
    [ProducesResponseType(typeof(AuthResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthResponse>> Login(
        LoginRequest request,
        CancellationToken cancellationToken)
    {
        var user = await userManager.FindByEmailAsync(request.Email.Trim());
        if (user is null)
        {
            return Unauthorized(new { message = "Invalid email or password." });
        }

        var result = await signInManager.CheckPasswordSignInAsync(
            user,
            request.Password,
            lockoutOnFailure: true);

        if (!result.Succeeded)
        {
            return Unauthorized(new { message = "Invalid email or password." });
        }

        return Ok(await CreateAuthResponseAsync(user, cancellationToken));
    }

    [HttpPost("refresh")]
    [ProducesResponseType(typeof(AuthResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AuthResponse>> Refresh(
        RefreshTokenRequest request,
        CancellationToken cancellationToken)
    {
        var refresh = await refreshTokenService.RotateAsync(
            request.RefreshToken,
            cancellationToken);

        if (refresh is null)
        {
            return Unauthorized(new { message = "Invalid or expired refresh token." });
        }

        var accessToken = tokenService.CreateToken(refresh.User);
        return Ok(new AuthResponse(
            "Token refreshed successfully.",
            accessToken.Value,
            refresh.Token,
            refresh.User.Email ?? string.Empty,
            accessToken.ExpiresAt,
            refresh.ExpiresAt));
    }

    private async Task<AuthResponse> CreateAuthResponseAsync(
        ApplicationUser user,
        CancellationToken cancellationToken)
    {
        var accessToken = tokenService.CreateToken(user);
        var refreshToken = await refreshTokenService.CreateAsync(user, cancellationToken);

        return new AuthResponse(
            "Authentication successful.",
            accessToken.Value,
            refreshToken.Token,
            user.Email ?? string.Empty,
            accessToken.ExpiresAt,
            refreshToken.ExpiresAt);
    }
}
