// Nom : Ahmet Ibrahima Diene
// Numéro étudiant : 300157381
// Cours : INF1083 - Semaine 10 : Services dans Blazor

using RecipeApp.Models;

namespace RecipeApp.Services;

public sealed class RecipeService : IRecipeService
{
    private readonly List<Recipe> recipes =
    [
        new() { Name = "Pizza", CookingTime = 30 },
        new() { Name = "Pasta", CookingTime = 20 },
        new() { Name = "Soup", CookingTime = 45 }
    ];

    public List<Recipe> GetRecipes()
    {
        return recipes.ToList();
    }

    public void AddRecipe(Recipe recipe)
    {
        recipes.Add(recipe);
    }

    public void DeleteRecipe(Guid id)
    {
        recipes.RemoveAll(x => x.Id == id);
    }
}
