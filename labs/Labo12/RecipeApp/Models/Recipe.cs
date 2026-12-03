using System.ComponentModel.DataAnnotations;

namespace RecipeApp.Models;

public class Recipe
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required, MaxLength(120)]
    public string Title { get; set; } = string.Empty;

    [MaxLength(300)]
    public string? Description { get; set; }

    [Range(1, 48)]
    public int Servings { get; set; } = 4;

    public List<string> Tags { get; set; } = new();
    public List<IngredientLine> Ingredients { get; set; } = new();
    public List<InstructionStep> Steps { get; set; } = new();
    public DateTime CreatedUtc { get; set; } = DateTime.UtcNow;
}
