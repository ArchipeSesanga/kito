namespace Kito.Domain;

/// <summary>A text from Kito to one person, written by a staff member. People can't answer it.</summary>
public class Message
{
    public Guid Id { get; set; }                   // made by the phone, so a retry is saved only once
    public Guid CentreId { get; set; }
    public Centre Centre { get; set; } = null!;
    public Guid RecipientUserId { get; set; }
    public User RecipientUser { get; set; } = null!;
    public Guid SenderUserId { get; set; }         // kept for the crèche, never shown to the recipient
    public User SenderUser { get; set; } = null!;
    public required string Text { get; set; }
    public DateTimeOffset SentAt { get; set; }
    public DateTimeOffset? ReadAt { get; set; }    // empty = not read yet
}
