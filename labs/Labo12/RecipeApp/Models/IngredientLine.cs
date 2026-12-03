using System.ComponentModel.DataAnnotations;

namespace RecipeApp.Models;

public class IngredientLine
{
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required, MaxLength(100)]
    public string Name { get; set; } = string.Empty;

    public Quantity Qty { get; set; } = new Quantity { Amount = 1, Unit = Unit.Piece };

    [MaxLength(200)]
    public string? Notes { get; set; }
}
