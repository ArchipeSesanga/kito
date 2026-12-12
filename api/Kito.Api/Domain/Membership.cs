namespace Kito.Api.Domain;

public class Membership
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Role Role { get; set; }
}