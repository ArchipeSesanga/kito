namespace Kito.Api.Domain;

/// <summary>A person with a Kito account.</summary>
public class User
{
    public Guid Id { get; set; }
    public required string FirebaseUid { get; set; }   // link to the Firebase account
    public required string Email { get; set; }
    public bool EmailVerified { get; set; }             // only verified people can be found or invited
    public required string DisplayName { get; set; }
    public required string AppId { get; set; }         // handle like "myrsa101"
}