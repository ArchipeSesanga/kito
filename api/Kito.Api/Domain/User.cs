namespace Kito.Api.Domain;

public class User
{
    public Guid Id { get; set; }
    public required string FirebaseUid { get; set; }   // link to the Firebase account
    public required string Email { get; set; }
    public required string DisplayName { get; set; }
    public required string AppId { get; set; }         // handle like "myrsa101"
}