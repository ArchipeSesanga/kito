using Kito.Application.Common;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>Shared by the controllers: who is calling, and how a result becomes a response.</summary>
public abstract class KitoController : ControllerBase
{
    // Who you are comes from the checked Firebase token, never from the body
    protected string? FirebaseUid => User.FindFirst("user_id")?.Value;

    protected IActionResult Respond<T>(Result<T> result) =>
        result.Error is null ? Ok(result.Value) : Refuse(result.Error);

    protected IActionResult Respond(Result result) =>
        result.Error is null ? NoContent() : Refuse(result.Error);

    private IActionResult Refuse(Error error) => error.Kind switch
    {
        ErrorKind.NotFound => NotFound(),   // 404, never 403
        ErrorKind.Invalid => ValidationProblem(detail: error.Detail),
        ErrorKind.Conflict => Problem(statusCode: 409, title: error.Title, detail: error.Detail),
        _ => throw new InvalidOperationException($"No response for {error.Kind}"),
    };
}
