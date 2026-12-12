namespace Kito.Api.Domain;

/// <summary>One amount the crèche charged for a child, like a month's school fee.</summary>
public class FeeCharge
{
    public Guid Id { get; set; }
    public Guid ChildId { get; set; }
    public Child Child { get; set; } = null!;
    public long AmountCents { get; set; }          // cents, so 35000 = R350.00
    public required string Description { get; set; }
    public DateOnly DueDate { get; set; }
    public DateTimeOffset? PaidAt { get; set; }    // empty = still owed
}
