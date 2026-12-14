namespace Kito.Application.Contracts;

/// <summary>What a parent sends to create a pickup code.</summary>
/// <param name="ChildId">The child to be collected.</param>
/// <param name="CollectorId">Who collects. Leave empty (null) if the parent collects.</param>
/// <param name="Date">The pickup day, like 2026-12-12.</param>
/// <param name="From">Start of the window, South African time, like 15:00.</param>
/// <param name="Until">End of the window, South African time, like 18:00.</param>
public record CreatePickupCodeRequest(Guid ChildId, Guid? CollectorId, DateOnly Date, TimeOnly From, TimeOnly Until);

/// <summary>A new pickup code.</summary>
/// <param name="Id">The code's id. Use it to cancel.</param>
/// <param name="QrToken">Signed text to show as a QR code. The teacher's phone can check it offline.</param>
/// <param name="BackupCode">Short code to type in if the QR can't be scanned, like KT-4F7Q9X.</param>
/// <param name="CollectorName">The name the teacher must check.</param>
/// <param name="ValidFrom">Start of the window, in UTC.</param>
/// <param name="ValidUntil">End of the window, in UTC.</param>
public record PickupCodeResponse(Guid Id, string QrToken, string BackupCode, string CollectorName,
                                 DateTimeOffset ValidFrom, DateTimeOffset ValidUntil);

/// <summary>The cancelled codes a teacher's phone must refuse.</summary>
/// <param name="CancelledCodeIds">Ids of codes that are cancelled and not yet expired.</param>
/// <param name="AsOf">Server time of this list, in UTC.</param>
public record CancelledCodesResponse(IReadOnlyList<Guid> CancelledCodeIds, DateTimeOffset AsOf);

/// <summary>A code you can show at the crèche, or one you made for someone else.</summary>
/// <param name="Id">The code's id.</param>
/// <param name="ChildId">The child to be collected.</param>
/// <param name="ChildFirstName">The child's first name.</param>
/// <param name="CentreName">The crèche to fetch them from.</param>
/// <param name="CollectorName">Who is collecting.</param>
/// <param name="YouCollect">True if you are the one collecting. False for a code you made for someone else.</param>
/// <param name="QrToken">Signed text to show as a QR code.</param>
/// <param name="BackupCode">Short code, like KT-4F7Q9X.</param>
/// <param name="ValidFrom">Start of the window, in UTC.</param>
/// <param name="ValidUntil">End of the window, in UTC.</param>
public record MyPickupCode(Guid Id, Guid ChildId, string ChildFirstName, string CentreName, string CollectorName,
                           bool YouCollect, string QrToken, string BackupCode,
                           DateTimeOffset ValidFrom, DateTimeOffset ValidUntil);
