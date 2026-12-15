// CallerAuth.cs
// Firebase ID token'ından isteği yapanın uid'sini çıkarır ve sahiplik kontrolü yapar.
// Uygulama her isteğe "Authorization: Bearer <idToken>" ekler.
//
// Auth:RequireToken=false iken token göndermeyen eski uygulama sürümleri çalışmaya devam eder
// (geçiş dönemi). Token gönderen her istek ise mutlaka doğrulanır: geçersiz token 401,
// başkasının verisi 403.
namespace Luvia.WebApi;

public static class CallerAuth
{
    public static bool RequireToken { get; set; } = true;

    /// <summary>Doğrulanmış token'ın uid'si; token yoksa ya da geçersizse null.</summary>
    public static string? Uid(HttpContext ctx) =>
        ctx.User.Identity?.IsAuthenticated == true ? ctx.User.FindFirst("sub")?.Value : null;

    /// <summary>İstek ownerId'ye ait veriye erişebiliyorsa null, değilse hata sonucu döner.</summary>
    public static IResult? Check(HttpContext ctx, string ownerId)
    {
        var uid = Uid(ctx);
        if (uid is not null)
            return uid == ownerId ? null : Results.StatusCode(StatusCodes.Status403Forbidden);

        // Token gönderilmiş ama doğrulanamamış (süresi geçmiş, sahte...)
        if (ctx.Request.Headers.Authorization.Count > 0 || RequireToken)
            return Results.Unauthorized();

        return null;   // geçiş dönemi: token'sız eski istemci
    }
}
