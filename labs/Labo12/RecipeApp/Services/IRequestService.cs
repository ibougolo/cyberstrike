using RecipeApp.Models;

namespace RecipeApp.Services;

public interface IRequestService
{
    void AddRequest(Guid recipeId, string user);
    List<RecipeRequest> GetAll();
    int GetCountForRecipe(Guid recipeId);
}
