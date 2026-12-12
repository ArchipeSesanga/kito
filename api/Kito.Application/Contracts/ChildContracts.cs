namespace Kito.Application.Contracts;

/// <summary>One child's details.</summary>
/// <remarks>Teachers don't see money: for them the two fee fields are null.</remarks>
/// <param name="Id">The child's id.</param>
/// <param name="FirstName">First name.</param>
/// <param name="LastName">Last name.</param>
/// <param name="CentreName">The crèche the child attends.</param>
/// <param name="ClassName">The child's class.</param>
/// <param name="FeesOwedCents">All unpaid fees added up, in cents (35000 = R350.00), including ones not due yet. Null for teachers.</param>
/// <param name="Fees">Every fee, oldest due date first. Null for teachers.</param>
/// <param name="Attendance">Check-ins and check-outs from the last 30 days, newest first.</param>
public record ChildDetailResponse(Guid Id, string FirstName, string LastName,
                                  string CentreName, string ClassName,
                                  long? FeesOwedCents,
                                  IReadOnlyList<ChildFee>? Fees,
                                  IReadOnlyList<ChildAttendance> Attendance);

/// <summary>One fee.</summary>
/// <param name="Id">The fee's id.</param>
/// <param name="AmountCents">The amount in cents.</param>
/// <param name="Description">What it is for.</param>
/// <param name="DueDate">The day it must be paid (South African date).</param>
/// <param name="PaidAt">When it was paid, in UTC. Empty if still owed.</param>
public record ChildFee(Guid Id, long AmountCents, string Description, DateOnly DueDate, DateTimeOffset? PaidAt);

/// <summary>One check-in or check-out.</summary>
/// <param name="Type">CheckIn or CheckOut.</param>
/// <param name="OccurredAt">When it happened, in UTC.</param>
/// <param name="RecordedBy">The role of the person who recorded it. Never their name.</param>
public record ChildAttendance(string Type, DateTimeOffset OccurredAt, string RecordedBy);
