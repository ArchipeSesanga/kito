namespace Kito.Application.Common;

/// <summary>What the checked login token says. Never taken from a request body.</summary>
public record Login(string? FirebaseUid, string? Email, bool EmailVerified);
