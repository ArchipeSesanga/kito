namespace Kito.Api.Domain;

public class AttendanceEvent
{
    public Guid Id { get; set; }                        // made on the phone
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public AttendanceType Type { get; set; }
    public DateTimeOffset OccurredAt { get; set; }      // when it happened (phone time)
    public DateTimeOffset ReceivedAt { get; set; }      // when the server got it
    public Guid RecordedByUserId { get; set; }
    public required string DeviceId { get; set; }
}