using System.ComponentModel;
using Kito.Application.Contracts;
using Microsoft.AspNetCore.Mvc;

namespace Kito.Api.Controllers;

/// <summary>A quick "is the API running?" check.</summary>
[ApiController]
[Description("A quick check that the API is running. No login needed.")]
[Route("api/v1/health")]
public class HealthController : ControllerBase
{
    /// <summary>Check that the API is running</summary>
    /// <remarks>Needs no login. It does not check the database.</remarks>
    /// <response code="200">The API is up.</response>
    [HttpGet]
    [ProducesResponseType<HealthResponse>(StatusCodes.Status200OK)]
    public IActionResult Get() => Ok(new HealthResponse("ok"));
}