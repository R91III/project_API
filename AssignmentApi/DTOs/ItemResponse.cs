namespace AssignmentApi.DTOs;

public sealed record ItemResponse(
    int Id,
    string Name,
    string? Description,
    decimal Price,
    DateTime CreatedAt);
