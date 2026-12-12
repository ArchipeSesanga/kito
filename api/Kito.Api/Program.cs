using System.Reflection.Metadata.Ecma335;
using Kito.Api.Middleware;
using Scalar.AspNetCore;
using Kito.Api.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// --- Services ---
builder.Services.AddControllers();   // turn on controllers
builder.Services.AddOpenApi();       // creates the API description (used by Scalar later)

// Standard error format (problem+json) with a tracking number on every error
builder.Services.AddProblemDetails(options =>
{
    options.CustomizeProblemDetails = ctx =>
        ctx.ProblemDetails.Extensions["correlationId"] = ctx.HttpContext.TraceIdentifier;
});

builder.Services.AddDbContext<KitoDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("DefaultConnection")));

var app = builder.Build();

// --- Request pipeline (order matters) ---
app.UseMiddleware<CorrelationIdMiddleware>(); // 1. give every request a tracking number
app.UseExceptionHandler();                    // 2. crashes become problem+json
app.UseStatusCodePages();                     // 3. 404 etc. become problem+json

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();               // the description: /openapi/v1.json
    app.MapScalarApiReference();    // the docs page: /scalar
}

app.UseHttpsRedirection();

app.MapControllers();                         // use the routes from the controller files

app.Run();

// Lets the test project start the API
public partial class Program { }