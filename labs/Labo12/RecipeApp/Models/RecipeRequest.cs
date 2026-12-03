namespace RecipeApp.Models;

public class RecipeRequest
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid RecipeId { get; set; }
    public string? RequestedBy { get; set; }
    public DateTime RequestedOn { get; set; } = DateTime.UtcNow;
}
