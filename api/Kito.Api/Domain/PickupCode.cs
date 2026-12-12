namespace Kito.Api.Domain;

public class PickupCode
{
    public Guid Id { get; set; }
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Guid CollectorId { get; set; }               // who may collect the child
    public Collector Collector { get; set; } = null!;
    public required string CollectorName { get; set; }  // shown to the teacher offline
    public required string BackupCode { get; set; }     // typed in by the teacher
    public DateTimeOffset ValidFrom { get; set; }       // start of the pickup window
    public DateTimeOffset ValidUntil { get; set; }      // end of the pickup window
    public DateTimeOffset CreatedAt { get; set; }
}
