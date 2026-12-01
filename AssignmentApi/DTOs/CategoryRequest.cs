using System.ComponentModel.DataAnnotations;

namespace AssignmentApi.DTOs;

public sealed class CategoryRequest
{
    [Required]
    [StringLength(100, MinimumLength = 1)]
    public string Name { get; set; } = string.Empty;
}
