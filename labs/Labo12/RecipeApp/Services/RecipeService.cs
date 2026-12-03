using RecipeApp.Models;

namespace RecipeApp.Services;

public class RecipeService : IRecipeService
{
    private readonly List<Recipe> _recipes = new();

    public RecipeService()
    {
        // Une recette de départ pour ne pas démarrer avec une liste vide.
        _recipes.Add(new Recipe
        {
            Title = "Spaghetti aglio e olio",
            Description = "Pâtes ail & huile d’olive.",
            Servings = 2,
            Tags = new() { "italien", "rapide" },
            Ingredients =
            {
                new IngredientLine { Name = "Spaghetti", Qty = new Quantity { Amount = 200, Unit = Unit.Gram } },
                new IngredientLine { Name = "Gousses d’ail", Qty = new Quantity { Amount = 3, Unit = Unit.Piece } },
                new IngredientLine { Name = "Huile d’olive", Qty = new Quantity { Amount = 3, Unit = Unit.Tablespoon } },
                new IngredientLine { Name = "Flocons de piment", Qty = new Quantity { Amount = 0.5m, Unit = Unit.Teaspoon } },
                new IngredientLine { Name = "Persil", Qty = new Quantity { Amount = 2, Unit = Unit.Tablespoon } },
                new IngredientLine { Name = "Sel", Qty = new Quantity { Amount = 1, Unit = Unit.Teaspoon } }
            },
            Steps =
            {
                new InstructionStep { Order = 1, Text = "Cuire les pâtes dans l’eau salée." },
                new InstructionStep { Order = 2, Text = "Dorer doucement l’ail dans l’huile." },
                new InstructionStep { Order = 3, Text = "Ajouter piment & persil; mélanger." }
            }
        });
    }

    public List<Recipe> GetAll()
    {
        // Une copie triée : la page ne reçoit jamais la liste interne.
        return _recipes.OrderBy(r => r.Title).ToList();
    }

    public Recipe? Get(Guid id)
    {
        return _recipes.FirstOrDefault(r => r.Id == id);
    }

    public Recipe Add(Recipe recipe)
    {
        _recipes.Add(recipe);
        return recipe;
    }

    public bool Update(Recipe recipe)
    {
        int index = _recipes.FindIndex(r => r.Id == recipe.Id);
        if (index < 0)
            return false;

        _recipes[index] = recipe;
        return true;
    }

    public bool Delete(Guid id)
    {
        Recipe? recipe = _recipes.FirstOrDefault(r => r.Id == id);
        if (recipe is null)
            return false;

        _recipes.Remove(recipe);
        return true;
    }
}
