namespace Kito.Api.Domain;

/// <summary>Someone a parent trusts to collect their children. May or may not have a Kito account.</summary>
public class Collector
{
    public Guid Id { get; set; }
    public Guid ParentUserId { get; set; }
    public User ParentUser { get; set; } = null!;
    public Guid? CollectorUserId { get; set; }          // null = no Kito account
    public User? CollectorUser { get; set; }
    public required string FirstName { get; set; }
    public required string LastName { get; set; }
    public string? Email { get; set; }                  // for people without an account
    public CollectorStatus Status { get; set; }
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset? RemovedAt { get; set; }      // set when the parent removes them
}