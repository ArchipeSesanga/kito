namespace Kito.Application.Contracts;

/// <summary>Send a message from Kito to one person.</summary>
/// <param name="Id">Made by the phone. Reuse it when retrying, so the message is sent only once.</param>
/// <param name="ToUserId">Any Kito user.</param>
/// <param name="Text">1 to 1000 characters.</param>
public record SendMessageRequest(Guid Id, Guid ToUserId, string Text);

/// <summary>A message Kito sent me.</summary>
/// <param name="Id">The message id.</param>
/// <param name="Text">What it says.</param>
/// <param name="SentAt">When it was sent, in UTC.</param>
/// <param name="IsRead">False until you mark it as read.</param>
public record MyMessage(Guid Id, string Text, DateTimeOffset SentAt, bool IsRead);

/// <summary>Mark my messages as read.</summary>
/// <param name="Ids">The messages that were shown. Ones that aren't yours are ignored.</param>
public record ReadMessagesRequest(IReadOnlyList<Guid> Ids);
