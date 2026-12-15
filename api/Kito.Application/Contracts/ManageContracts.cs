namespace Kito.Application.Contracts;

/// <summary>Which users to list.</summary>
public enum UserFilter
{
    /// <summary>Everyone.</summary>
    All,
    /// <summary>Parents at this centre.</summary>
    Parents,
    /// <summary>Practitioners and admins at this centre.</summary>
    Staff,
    /// <summary>People with no role at this centre.</summary>
    NotLinked,
}

/// <summary>One page of users.</summary>
/// <param name="Users">Up to 50, sorted by name.</param>
/// <param name="Page">This page's number, starting at 1.</param>
/// <param name="HasMore">True if there is another page after this one.</param>
public record CentreUserPage(IReadOnlyList<CentreUser> Users, int Page, bool HasMore);

/// <summary>Someone with a Kito account. No email or phone number: staff only need the name and App ID.</summary>
/// <param name="Id">Their Kito user id.</param>
/// <param name="DisplayName">Their name.</param>
/// <param name="AppId">Their unique handle.</param>
/// <param name="RolesHere">Parent, Practitioner and/or Admin at this centre. Empty if none.</param>
/// <param name="ChildrenHere">How many children at this centre they are a parent of.</param>
public record CentreUser(Guid Id, string DisplayName, string AppId, IReadOnlyList<string> RolesHere, int ChildrenHere);

/// <summary>Add a child and their parent.</summary>
/// <param name="Id">Made by the phone. Reuse it when retrying, so the child is saved only once.</param>
/// <param name="FirstName">1 to 100 characters.</param>
/// <param name="LastName">1 to 100 characters.</param>
/// <param name="ClassGroupId">A class at this centre.</param>
/// <param name="ParentUserId">Any Kito user. They become a Parent at this centre if they aren't already.</param>
public record AddChildRequest(Guid Id, string FirstName, string LastName, Guid ClassGroupId, Guid ParentUserId);

/// <summary>Link another parent to a child.</summary>
/// <param name="ParentUserId">Any Kito user. They become a Parent at this centre if they aren't already.</param>
public record LinkParentRequest(Guid ParentUserId);

/// <summary>Make someone staff.</summary>
/// <param name="UserId">Any Kito user. They become a Practitioner (teacher) at this centre.</param>
public record AddStaffRequest(Guid UserId);

/// <summary>A child at the centre.</summary>
/// <param name="Id">The child's id.</param>
/// <param name="FirstName">First name.</param>
/// <param name="LastName">Last name.</param>
/// <param name="ClassGroupId">The child's class.</param>
/// <param name="ClassName">The class name.</param>
public record FamilyChild(Guid Id, string FirstName, string LastName, Guid ClassGroupId, string ClassName);

/// <summary>A parent at the centre and their children there.</summary>
/// <param name="ParentId">The parent's Kito user id.</param>
/// <param name="DisplayName">The parent's name.</param>
/// <param name="AppId">The parent's App ID.</param>
/// <param name="Children">Their children at this centre, sorted by first name. Can be empty.</param>
public record Family(Guid ParentId, string DisplayName, string AppId, IReadOnlyList<FamilyChild> Children);

/// <summary>A class at the centre.</summary>
/// <param name="Id">The class id.</param>
/// <param name="Name">The class name, like "Sunflowers".</param>
public record CentreClass(Guid Id, string Name);
