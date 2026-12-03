using RecipeApp.Models;

namespace RecipeApp.Services;

public interface IChatService
{
    Task<ChatResponse> AskAsync(
        ChatRequest request,
        CancellationToken cancellationToken = default);
}
