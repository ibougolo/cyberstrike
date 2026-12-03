using RecipeApp.Models;

namespace RecipeApp.Services;

public interface IRecipeService
{
    List<Recipe> GetAll();
    Recipe? Get(Guid id);
    Recipe Add(Recipe recipe);
    bool Update(Recipe recipe);
    bool Delete(Guid id);
}
