// Nom : Ahmet Ibrahima Diene
// Numéro étudiant : 300157381
// Cours : INF1083 - Semaine 10 : Services dans Blazor

using RecipeApp.Models;

namespace RecipeApp.Services;

public interface IRecipeService
{
    List<Recipe> GetRecipes();
    void AddRecipe(Recipe recipe);
    void DeleteRecipe(Guid id);
}
