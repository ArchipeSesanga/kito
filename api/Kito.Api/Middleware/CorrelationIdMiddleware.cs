namespace Kito.Api.Middleware;

/// <summary>
/// Gives every request a tracking number. It is returned in the X-Correlation-Id header,
/// added to error responses as "correlationId", and attached to the logs of that request.
/// To debug a user's error, ask for this number and search the logs for it.
/// </summary>
public class CorrelationIdMiddleware(RequestDelegate next)
{
    public const string Header = "X-Correlation-Id";

    public async Task Invoke(HttpContext context, ILogger<CorrelationIdMiddleware> logger)
    {
        // use the caller's id if they sent one, otherwise make a new one
        var id = context.Request.Headers[Header].FirstOrDefault() ?? Guid.NewGuid().ToString();
        context.TraceIdentifier = id;
        context.Response.Headers[Header] = id;

        using (logger.BeginScope(new Dictionary<string, object> { ["CorrelationId"] = id }))
        {
            await next(context);
        }
    }
}