using System.ComponentModel;
using System.Reflection;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc.Controllers;
using Microsoft.AspNetCore.OpenApi;
using Microsoft.OpenApi;

namespace Kito.Api.ApiDocs;

/// <summary>
/// The parts of the API docs that /// comments can't provide:
/// the introduction, the description of each controller, and the login box in Scalar.
/// </summary>
public static class KitoOpenApi
{
    private const string Bearer = "Bearer";

    private const string Introduction = """
        The backend for Kito, the app crèches use for attendance and safe child pickup.

        **Login.** Every endpoint except Health needs a Firebase ID token: `Authorization: Bearer <token>`.
        The first time, call `POST /api/v1/me` to create your Kito account.

        **Errors** are problem+json. Each one has a `correlationId` you can search for in the server logs.

        **404 instead of 403.** Asking for something that isn't yours gives 404, so nobody can find out what exists.

        **Times** are sent and stored in UTC. Pickup windows are typed in South African time.
        """;

    public static void AddKitoDocs(this OpenApiOptions options)
    {
        options.AddDocumentTransformer((document, context, _) =>
        {
            document.Info.Title = "Kito API";
            document.Info.Description = Introduction;

            // Lets you paste a token into Scalar and try the endpoints
            document.Components ??= new OpenApiComponents();
            document.Components.SecuritySchemes ??= new Dictionary<string, IOpenApiSecurityScheme>();
            document.Components.SecuritySchemes[Bearer] = new OpenApiSecurityScheme
            {
                Type = SecuritySchemeType.Http,
                Scheme = "bearer",
                BearerFormat = "JWT",
                Description = "A Firebase ID token.",
            };

            // Each controller's [Description] becomes the text above its group of endpoints
            var controllers = context.DescriptionGroups
                .SelectMany(g => g.Items)
                .Select(i => i.ActionDescriptor)
                .OfType<ControllerActionDescriptor>();
            foreach (var controller in controllers)
            {
                var tag = document.Tags?.FirstOrDefault(t => t.Name == controller.ControllerName);
                if (tag is not null)
                    tag.Description = controller.ControllerTypeInfo.GetCustomAttribute<DescriptionAttribute>()?.Description;
            }

            return Task.CompletedTask;
        });

        // Put a lock on the endpoints that need a login
        options.AddOperationTransformer((operation, context, _) =>
        {
            if (context.Description.ActionDescriptor.EndpointMetadata.OfType<IAuthorizeData>().Any())
                operation.Security = [new() { [new OpenApiSecuritySchemeReference(Bearer, context.Document)] = [] }];

            return Task.CompletedTask;
        });
    }
}
