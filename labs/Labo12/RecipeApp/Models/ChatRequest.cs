namespace RecipeApp.Models;

public sealed class ChatRequest
{
    public string Message { get; set; } = string.Empty;
    public string ExtraInstructions { get; set; } = string.Empty;
}
