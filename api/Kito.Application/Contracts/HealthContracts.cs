namespace Kito.Application.Contracts;

/// <summary>The answer from the health check.</summary>
/// <param name="Status">"ok" when the API is running.</param>
public record HealthResponse(string Status);
