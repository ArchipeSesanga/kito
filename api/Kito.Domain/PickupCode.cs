using System.Security.Cryptography;

namespace Kito.Domain;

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

    // Like "KT-4F7Q9X". No 0/O or 1/I, so it's easy to read out loud.
    public static string NewBackupCode() =>
        "KT-" + RandomNumberGenerator.GetString("ABCDEFGHJKLMNPQRSTUVWXYZ23456789", 6);
}
