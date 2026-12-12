namespace Kito.Api.Domain;

/// <summary>A class at a centre, like "Sunflowers".</summary>
public class ClassGroup
{
    public Guid Id { get; set; }
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public required string Name { get; set; }
}