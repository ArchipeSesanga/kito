namespace Kito.Api.Domain;

public class ClassGroup
{
    public Guid Id { get; set; }
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public required string Name { get; set; }
}