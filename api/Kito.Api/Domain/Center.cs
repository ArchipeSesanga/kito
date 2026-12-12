namespace Kito.Api.Domain;

/// <summary>A crèche. Most data belongs to one centre.</summary>
public class Centre
{
    public Guid Id { get; set; }
    public required string Name { get; set; }
}