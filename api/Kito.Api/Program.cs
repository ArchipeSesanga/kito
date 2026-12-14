using Kito.Api.ApiDocs;
using Kito.Api.Common;
using Kito.Api.Middleware;
using Scalar.AspNetCore;
using Kito.Application;
using Kito.Infrastructure;
using Kito.Infrastructure.Persistence;
using Microsoft.AspNetCore.Authentication.JwtBearer;

var builder = WebApplication.CreateBuilder(args);

// --- Services ---
// Turn on controllers, and send enums as words ("CheckIn") instead of numbers
builder.Services.AddControllers()
    .AddJsonOptions(o => o.JsonSerializerOptions.Converters.Add(
        new System.Text.Json.Serialization.JsonStringEnumConverter()));

// Numbers are numbers, not strings, so the API description gives one type per field
builder.Services.ConfigureHttpJsonOptions(o =>
    o.SerializerOptions.NumberHandling = System.Text.Json.Serialization.JsonNumberHandling.Strict);

// The API description used by Scalar. Its text comes from the /// comments and from ApiDocs/.
builder.Services.AddOpenApi(options => options.AddKitoDocs());

// Standard error format (problem+json) with a tracking number on every error
builder.Services.AddProblemDetails(options =>
{
    options.CustomizeProblemDetails = ctx =>
        ctx.ProblemDetails.Extensions["correlationId"] = ctx.HttpContext.TraceIdentifier;
});

// The use cases, then the database and signing key they need
builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);

var firebaseProjectId = builder.Configuration["Firebase:ProjectId"];
builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        // Firebase makes the token, we only check it
        options.Authority = $"https://securetoken.google.com/{firebaseProjectId}";
        options.TokenValidationParameters = new()
        {
            ValidateIssuer = true,
            ValidIssuer = $"https://securetoken.google.com/{firebaseProjectId}",
            ValidateAudience = true,
            ValidAudience = firebaseProjectId,
            ValidateLifetime = true,
        };
    });

// The clock is injected so tests can control time
builder.Services.AddSingleton(TimeProvider.System);

builder.Services.AddAuthorization();
builder.Services.AddRateLimiter(RateLimits.Configure);

var app = builder.Build();

// --- Request pipeline (order matters) ---
app.UseMiddleware<CorrelationIdMiddleware>(); // 1. give every request a tracking number
app.UseExceptionHandler();                    // 2. crashes become problem+json
app.UseStatusCodePages();                     // 3. 404 etc. become problem+json

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();               // the description: /openapi/v1.json
    app.MapScalarApiReference();    // the docs page: /scalar
    await DevSeeder.SeedAsync(app.Services);   // fake data, Development only
}

app.UseHttpsRedirection();

app.UseAuthentication();   // who are you? (checks the Firebase token)
app.UseAuthorization();    // are you allowed?
app.UseRateLimiter();      // too many calls? (after login, so we know who is calling)

app.MapControllers();                         // use the routes from the controller files

app.Run();

// Lets the test project start the API
public partial class Program { }