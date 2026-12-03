using System.ComponentModel.DataAnnotations;

namespace RecipeApp.Models;

public class InstructionStep
{
    public int Order { get; set; }

    [Required, MaxLength(500)]
    public string Text { get; set; } = string.Empty;
}
