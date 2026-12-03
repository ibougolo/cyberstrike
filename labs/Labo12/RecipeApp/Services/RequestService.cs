using RecipeApp.Models;

namespace RecipeApp.Services;

public class RequestService : IRequestService
{
    private readonly List<RecipeRequest> _requests = new();

    public void AddRequest(Guid recipeId, string user)
    {
        _requests.Add(new RecipeRequest { RecipeId = recipeId, RequestedBy = user });
    }

    public List<RecipeRequest> GetAll()
    {
        return _requests.ToList();
    }

    public int GetCountForRecipe(Guid recipeId)
    {
        return _requests.Count(r => r.RecipeId == recipeId);
    }
}
