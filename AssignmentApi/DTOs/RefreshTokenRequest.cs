using System.ComponentModel.DataAnnotations;

namespace AssignmentApi.DTOs;

public sealed class RefreshTokenRequest
{
    [Required]
    [StringLength(200, MinimumLength = 20)]
    public string RefreshToken { get; set; } = string.Empty;
}
