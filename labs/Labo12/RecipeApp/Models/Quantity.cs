using System.ComponentModel.DataAnnotations;

namespace RecipeApp.Models;

public class Quantity
{
    [Range(0.0, 10000)]
    public decimal Amount { get; set; }

    public Unit Unit { get; set; } = Unit.Piece;
}
