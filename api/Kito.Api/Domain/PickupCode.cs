namespace Kito.Api.Domain;

/// <summary>Permission to collect one child within a time window. Good for one release only.</summary>
public class PickupCode
{
    public Guid Id { get; set; }
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Guid? CollectorId { get; set; }              // null = the parent collects
    public Collector? Collector { get; set; }
    public required string CollectorName { get; set; }  // shown to the teacher offline
    public required string BackupCode { get; set; }     // typed in by the teacher
    public DateTimeOffset ValidFrom { get; set; }       // start of the pickup window
    public DateTimeOffset ValidUntil { get; set; }      // end of the pickup window
    public Guid CreatedByUserId { get; set; }           // the parent who made it
    public DateTimeOffset CreatedAt { get; set; }
    public DateTimeOffset? CancelledAt { get; set; }    // null = not cancelled
}
