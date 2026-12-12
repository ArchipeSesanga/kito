using Kito.Api.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Kito.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/v1/me")]
public class MeController(KitoDbContext db) : ControllerBase
{
    // Who am I, and which centres and children do I have?
    [HttpGet]
    public async Task<IActionResult> Get(CancellationToken ct)
    {
        var user = await db.CurrentUserAsync(User, ct);
        if (user is null) return NotFound();

        var memberships = await db.Memberships.Where(m => m.UserId == user.Id)
            .Select(m => new { m.CentreId, centreName = m.Centre.Name, role = m.Role.ToString() }).ToListAsync(ct);
        var children = await db.Guardians.Where(g => g.UserId == user.Id)
            .Select(g => new { g.Child.Id, g.Child.FirstName, g.Child.CentreId }).ToListAsync(ct);
        var collectors = await db.Collectors.Where(c => c.ParentUserId == user.Id)
            .Select(c => new { c.Id, c.FirstName, c.LastName, status = c.Status.ToString() }).ToListAsync(ct);

        return Ok(new { user.Id, user.DisplayName, user.AppId, memberships, children, collectors });
    }
}