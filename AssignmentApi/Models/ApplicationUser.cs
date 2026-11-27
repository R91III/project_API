using Microsoft.AspNetCore.Identity;

namespace AssignmentApi.Models;

public sealed class ApplicationUser : IdentityUser
{
    public string FullName { get; set; } = string.Empty;
}
