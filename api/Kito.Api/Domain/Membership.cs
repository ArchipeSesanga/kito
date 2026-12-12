namespace Kito.Api.Domain;

/// <summary>A user's role at a centre. A Practitioner membership is what gives a teacher access.</summary>
public class Membership
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Role Role { get; set; }
}