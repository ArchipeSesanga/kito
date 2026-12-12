namespace Kito.Api.Domain;

public class Child
{
    public Guid Id { get; set; }
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Guid ClassGroupId { get; set; }
    public ClassGroup ClassGroup { get; set; } = null!;
    public required string FirstName { get; set; }
    public required string LastName { get; set; }
}