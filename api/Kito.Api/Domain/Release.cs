namespace Kito.Api.Domain;

/// <summary>The record that a child was handed over using a pickup code.</summary>
public class Release
{
    public Guid Id { get; set; }                        // made on the phone
    public Guid PickupCodeId { get; set; }
    public PickupCode PickupCode { get; set; } = null!;
    public Guid ChildId { get; set; }
    public Guid PractitionerUserId { get; set; }
    public DateTimeOffset ReleasedAt { get; set; }
    public DateTimeOffset ReceivedAt { get; set; }
    public bool VerifiedOffline { get; set; }
    public bool IdChecked { get; set; }                 // for emailed codes
    public required string DeviceId { get; set; }
    public bool CodeWasCancelled { get; set; }   // used even though the parent had cancelled it
}