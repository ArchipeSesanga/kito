namespace Kito.Api.Domain;

public class PickupCode
{
    public Guid Id { get; set; }
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public Guid CollectorId { get; set; }                // who may collect the child
    public Collector Collector { get; set; } = null!;
    public required string BackupCode { get; set; }     // typed in by the teacher
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset ExpiresAt { get; set; }
}
