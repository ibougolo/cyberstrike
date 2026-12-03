using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using RecipeApp.Models;

namespace RecipeApp.Services;

public sealed class OpenAiChatService : IChatService
{
    private readonly IHttpClientFactory factory;

    public OpenAiChatService(IHttpClientFactory factory)
    {
        this.factory = factory;
    }

    public async Task<ChatResponse> AskAsync(
        ChatRequest request,
        CancellationToken cancellationToken = default)
    {
        // TODO 1 et 2  Valider la question et lire la clé.
        if (string.IsNullOrWhiteSpace(request.Message))
            throw new ArgumentException("Écrivez une question.");

        string? apiKey = Environment.GetEnvironmentVariable("OPENAI_API_KEY");
        if (string.IsNullOrWhiteSpace(apiKey))
            throw new InvalidOperationException("OPENAI_API_KEY est absente.");

        // TODO 3  Créer l’objet qui deviendra du JSON.
        var payload = new
        {
            model = Environment.GetEnvironmentVariable("OPENAI_MODEL")
                ?? "gpt-5-mini",
            instructions = "Réponds en français à un étudiant débutant. "
                + request.ExtraInstructions,
            input = request.Message
        };

        // TODO 4  Envoyer POST responses.
        HttpClient client = factory.CreateClient("OpenAI");

        using var message = new HttpRequestMessage(HttpMethod.Post, "responses");
        message.Headers.Authorization =
            new AuthenticationHeaderValue("Bearer", apiKey);
        message.Content = JsonContent.Create(payload);

        using HttpResponseMessage response =
            await client.SendAsync(message, cancellationToken);

        // TODO 5  Vérifier le statut.
        if (response.StatusCode == HttpStatusCode.Unauthorized)
            throw new InvalidOperationException("La clé API est invalide.");

        if (response.StatusCode == HttpStatusCode.BadRequest)
            throw new InvalidOperationException("La demande est invalide.");

        if ((int)response.StatusCode == 429)
            throw new InvalidOperationException("Limite atteinte. Réessayez plus tard.");

        if (!response.IsSuccessStatusCode)
            throw new InvalidOperationException(
                $"L’API a retourné {(int)response.StatusCode}.");

        // TODO 6  Extraire output_text.
        using JsonDocument json = await JsonDocument.ParseAsync(
            await response.Content.ReadAsStreamAsync(cancellationToken),
            cancellationToken: cancellationToken);

        string? answer = json.RootElement
            .GetProperty("output")
            .EnumerateArray()
            .Where(item => item.GetProperty("type").GetString() == "message")
            .SelectMany(item => item.GetProperty("content").EnumerateArray())
            .Where(item => item.GetProperty("type").GetString() == "output_text")
            .Select(item => item.GetProperty("text").GetString())
            .FirstOrDefault();

        return new ChatResponse
        {
            Answer = answer ?? "Aucun texte reçu."
        };
    }
}
