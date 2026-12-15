using Luvia.Application.DTOs;
using Luvia.Application.Features.Wardrobe;
using Luvia.Application.Interfaces;
using Luvia.Infrastructure.Repositories;
using Luvia.Infrastructure.Services;
using Luvia.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Luvia.Application.Features.Outfits;
using Luvia.Domain.Enums;
using System.Text.Json;
using System.Text.Json.Serialization;
using Luvia.Domain.Entities;
using Luvia.WebApi;
using Microsoft.AspNetCore.Authentication.JwtBearer;

var builder = WebApplication.CreateBuilder(args);

// ── Kimlik: Firebase ID token (uygulama "Authorization: Bearer <token>" gönderir) ──
var firebaseProject = builder.Configuration["Firebase:ProjectId"] ?? "kombinv1";
CallerAuth.RequireToken = builder.Configuration.GetValue("Auth:RequireToken", true);
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Authority = $"https://securetoken.google.com/{firebaseProject}";
        options.MapInboundClaims = false;   // "sub" = Firebase uid olarak kalsın
        options.TokenValidationParameters = new()
        {
            ValidateIssuer = true,
            ValidIssuer = $"https://securetoken.google.com/{firebaseProject}",
            ValidateAudience = true,
            ValidAudience = firebaseProject,
            ValidateLifetime = true,
        };
    });
builder.Services.AddAuthorization();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.Converters.Add(
        new System.Text.Json.Serialization.JsonStringEnumConverter());
});

// ── DI kayıtları ──────────────────────────────────────────────
//builder.Services.AddScoped<IImageAnalysisService, MockAnalysisService>();
builder.Services.AddScoped<IOutfitRecommender, RuleBasedRecommender>();
builder.Services.AddScoped<IWardrobeItemRepository, EfWardrobeItemRepository>();
builder.Services.AddScoped<AddWardrobeItemHandler>();
builder.Services.AddDbContext<LuviaDbContext>(opt =>
    opt.UseNpgsql(builder.Configuration.GetConnectionString("Default")));
builder.Services.AddHttpClient<IImageAnalysisService, PythonCvAnalysisService>(client =>
{
    client.BaseAddress = new Uri(builder.Configuration["CvService:BaseUrl"]!);
    client.Timeout = TimeSpan.FromSeconds(30);   // CV işlemi biraz sürebilir
})
.AddTypedClient<IImageAnalysisService>((httpClient, sp) =>
    new PythonCvAnalysisService(httpClient));
builder.Services.AddScoped<AddFullbodyItemsHandler>();
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
        policy.AllowAnyOrigin().AllowAnyHeader().AllowAnyMethod());
});

var app = builder.Build();

// ── Otomatik migration: DB tablolarını oluştur/güncelle ──
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<LuviaDbContext>();
    db.Database.Migrate();
}

app.UseSwagger();
app.UseSwaggerUI();

app.UseCors("AllowAll");
app.UseAuthentication();
app.UseAuthorization();

// ── Endpoint: fotoğraf URL'inden item ekle ────────────────────
app.MapPost("/wardrobe/items", async (
    AddItemRequest request,
    AddWardrobeItemHandler handler,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, request.UserId) is { } denied) return denied;
    var item = await handler.HandleAsync(request, ct);
    return Results.Ok(item);
});
// ── Endpoint: boydan fotoğraftan çoklu item ekle ──
app.MapPost("/wardrobe/items/fullbody", async (
    AddItemRequest request,
    AddFullbodyItemsHandler handler,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, request.UserId) is { } denied) return denied;
    var items = await handler.HandleAsync(request, ct);
    return Results.Ok(items);
});

// ── Endpoint: kullanıcının gardırobunu listele ────────────────
app.MapGet("/wardrobe/items/{userId}", async (
    string userId,
    IWardrobeItemRepository repo,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, userId) is { } denied) return denied;
    var items = await repo.GetByUserAsync(userId, ct);
    return Results.Ok(items);
});

app.MapDelete("/wardrobe/items/{id}", async (
    Guid id,
    IWardrobeItemRepository repo,
    IImageAnalysisService analysis,        // ← eklendi
    HttpContext http,
    CancellationToken ct) =>
{
    var item = await repo.GetByIdAsync(id, ct);
    if (item is null)
        return Results.NotFound();
    if (CallerAuth.Check(http, item.UserId) is { } denied) return denied;

    // Önce görselleri Storage'dan sil (best-effort). Orijinal genelde analizden sonra
    // zaten silinmiştir; eski kayıtlarda hâlâ duruyor olabilir.
    if (!string.IsNullOrEmpty(item.ProcessedImageUrl))
        await analysis.DeleteImageAsync(item.ProcessedImageUrl, ct);
    // Boydan fotoda aynı orijinali paylaşan başka parça varsa ona dokunma
    var siblings = await repo.GetByUserAsync(item.UserId, ct);
    if (!siblings.Any(s => s.Id != item.Id && s.OriginalImageUrl == item.OriginalImageUrl))
        await analysis.DeleteImageAsync(item.OriginalImageUrl, ct);

    // Sonra DB kaydını sil
    await repo.DeleteAsync(item, ct);
    await repo.SaveChangesAsync(ct);
    return Results.Ok();
});
// ── Endpoint: müsaitlik durumunu değiştir ──
app.MapPatch("/wardrobe/items/{id}/availability", async (
    Guid id,
    AvailabilityRequest body,
    IWardrobeItemRepository repo,
    HttpContext http,
    CancellationToken ct) =>
{
    var item = await repo.GetByIdAsync(id, ct);
    if (item is null) return Results.NotFound();
    if (CallerAuth.Check(http, item.UserId) is { } denied) return denied;

    item.SetAvailability(body.IsAvailable);
    await repo.SaveChangesAsync(ct);
    return Results.Ok();
});

app.MapPatch("/wardrobe/items/{id}/correct", async (
    Guid id, CorrectRequest req,
    IWardrobeItemRepository repo, HttpContext http, CancellationToken ct) =>
{
    var item = await repo.GetByIdAsync(id, ct);
    if (item is null) return Results.NotFound();
    if (CallerAuth.Check(http, item.UserId) is { } denied) return denied;
    item.CorrectAttributes(req.Category, req.Color, req.Season);
    await repo.SaveChangesAsync(ct);
    return Results.Ok();
});



app.MapGet("/outfits/{userId}", async (
    string userId, Season season, Formality formality,
        double? minTemp, double? maxTemp, string? condition,   // ← YENİ
    ColorName? preferredColor, Style? preferredStyle,
    int? offset,
    IWardrobeItemRepository repo, IOutfitRecommender recommender,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, userId) is { } denied) return denied;
    var wardrobe = await repo.GetByUserAsync(userId, ct);
    var context = new OutfitContext(season, formality, preferredColor, preferredStyle, minTemp, maxTemp, condition);
    var result = recommender.Recommend(wardrobe, context,5, offset ?? 0);   // ← OutfitResult

    // Eksik varsa: kombin yok, mesaj dön
    if (result.MissingMessage is not null)
    {
        return Results.Ok(new
        {
            outfits = Array.Empty<object>(),
            missingMessage = result.MissingMessage
        });
    }

    var outfits = result.Outfits.Select(o => new
    {
        score = Math.Round(o.Score, 2),
        items = o.Items.Select(i => new {
            i.Category,
            i.Color,
            i.Style,
            i.Kind,
            i.ProcessedImageUrl,
            i.IsLayered
        }),
        reasons = o.Reasons
    });

    return Results.Ok(new { outfits, missingMessage = (string?)null });
});

app.MapPost("/outfits/evaluate", async (
    EvaluateRequest req,
    IWardrobeItemRepository repo, IOutfitRecommender recommender,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, req.UserId) is { } denied) return denied;
    // Kullanıcının gardırobunu çek
    var wardrobe = await repo.GetByUserAsync(req.UserId, ct);

    // Seçilen ID'lere karşılık gelen item'ları bul (sırayı koru, null'ları at)
    var selected = req.ItemIds
        .Select(id => wardrobe.FirstOrDefault(w => w.Id == id))
        .Where(i => i is not null)
        .Cast<WardrobeItem>()
        .ToList();

    // Hiç geçerli parça yoksa
    if (selected.Count == 0)
        return Results.BadRequest(new { message = "Değerlendirilecek geçerli parça bulunamadı." });

    // Context: mevsim/formalite değerlendirmede zorunlu değil, varsayılan ver
    var context = new OutfitContext(req.Season, Formality.Casual, null, null);

    var (score, reasons) = recommender.Evaluate(selected, context);

    return Results.Ok(new
    {
        score = (int)Math.Round(score * 100),   // 0.0-1.0 → 0-100
        comments = reasons
    });
});

app.MapGet("/outfits/{userId}/daily", async (
    string userId, Season season, Formality formality,
        double? minTemp, double? maxTemp,   // ← YENİ
    IWardrobeItemRepository repo, IOutfitRecommender recommender,
    HttpContext http,
    CancellationToken ct) =>
{
    if (CallerAuth.Check(http, userId) is { } denied) return denied;
    var wardrobe = await repo.GetByUserAsync(userId, ct);
    var context = new OutfitContext(season, formality, null, null, minTemp, maxTemp);
    var today = DateOnly.FromDateTime(DateTime.UtcNow);

    var outfit = recommender.RecommendDaily(wardrobe, context, today);

    if (outfit is null)
        return Results.Ok(new { outfit = (object?)null, message = "Kombin önerisi için yeterli parça yok." });

    var result = new
    {
        score = Math.Round(outfit.Score, 2),
        items = outfit.Items.Select(i => new {
            i.Category,
            i.Color,
            i.Style,
            i.Kind,
            i.ProcessedImageUrl,
            i.IsLayered
        }),
        reasons = outfit.Reasons
    };

    return Results.Ok(new { outfit = result, message = (string?)null });
});
app.MapDelete("/users/{userId}", async (
    string userId,
    IWardrobeItemRepository repo,
    IImageAnalysisService analysis,
    HttpContext http,
    CancellationToken ct) =>
{
    // Hesap silme geri alınamaz: geçiş döneminde bile token şart
    if (CallerAuth.Uid(http) != userId) return Results.Unauthorized();

    // Önce Storage'daki bütün dosyalar (eski düz klasörlerdekiler tek tek, yenileri klasörce)
    var items = await repo.GetByUserAsync(userId, ct);
    foreach (var url in items.SelectMany(i => new[] { i.ProcessedImageUrl, i.OriginalImageUrl })
                             .Where(u => !string.IsNullOrEmpty(u)).Distinct())
        await analysis.DeleteImageAsync(url!, ct);
    await analysis.DeleteUserFilesAsync(userId, ct);

    await repo.DeleteByUserAsync(userId, ct);
    return Results.Ok(new { message = "Hesap verileri silindi." });
});

app.Run();

record CorrectRequest(Category Category, ColorName Color, Season Season);
record AvailabilityRequest(bool IsAvailable);
record EvaluateRequest(string UserId, List<Guid> ItemIds, Season Season);
