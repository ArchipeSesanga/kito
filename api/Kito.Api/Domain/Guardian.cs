namespace Kito.Api.Domain;

public class Guardian
{
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public Guid UserId { get; set; }
    public User User { get; set; } = null!;
}