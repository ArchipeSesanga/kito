namespace Kito.Api.Domain;

/// <summary>Links a parent to a child. This is what gives a parent access to the child.</summary>
public class Guardian
{
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
}