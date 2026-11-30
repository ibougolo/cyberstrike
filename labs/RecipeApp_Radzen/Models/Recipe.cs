// Nom : Ahmet Ibrahima Diene
// Numéro étudiant : 300157381
// Cours : INF1083 - Semaine 10 : Services dans Blazor

namespace RecipeApp.Models;

public sealed class Recipe
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Name { get; set; } = string.Empty;
    public int CookingTime { get; set; }
}
