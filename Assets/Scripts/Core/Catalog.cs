using System;
using System.Collections.Generic;
using System.Linq;

namespace KI
{
    public sealed class Illusion
    {
        public string Id;
        public string Title;
        /// <summary>One line telling the viewer what to look for.</summary>
        public string Tip;
        /// <summary>Set for the original illusions, which are scenes rather than shaders.</summary>
        public string Scene;
        public int Variant;
        /// <summary>Playback speed of a scene, lowered where the original flashes too fast to be safe.</summary>
        public float SceneSpeed = 1f;
        public Pack Pack;

        public string ShaderPath => "Illusions/" + (Scene == null ? Id : "Classic");
    }

    public sealed class Pack
    {
        public string Id;
        public string Title;
        public string Tagline;
        /// <summary>Null for free packs.</summary>
        public string ProductId;
        /// <summary>Null for free packs, which belong to no season.</summary>
        public Season Season;
        public IReadOnlyList<Illusion> Illusions;

        public bool IsFree => ProductId == null;
    }

    /// <summary>
    /// A set of paid packs released together. Its pass is bought once and never
    /// expires, and it does not include other seasons.
    /// </summary>
    public sealed class Season
    {
        public int Number;
        public IReadOnlyList<Pack> Packs;

        public string Title => "Season " + Number;
        public int IllusionCount => Packs.Sum(p => p.Illusions.Count);
        /// <summary>Every pack in this season.</summary>
        public string PassId => Products.ForSeason(Number);
        /// <summary>Every pack in this season, plus no ads.</summary>
        public string UltimateId => Products.ForSeason(Number) + ".ultimate";
    }

    /// <summary>
    /// Every store product. IDs are permanent once created in App Store Connect
    /// or Play Console, so never rename one.
    /// </summary>
    public static class Products
    {
        const string Prefix = "com.morganhouston.kaleidoscopicillusions.";

        public const string RemoveAds = Prefix + "removeads";

        public static string ForPack(string packId) => Prefix + "pack." + packId;

        public static string ForSeason(int number) => Prefix + "season" + number;

        public static IEnumerable<string> All =>
            Catalog.Seasons
                .SelectMany(s => s.Packs.Select(p => p.ProductId).Concat(new[] { s.PassId, s.UltimateId }))
                .Concat(new[] { RemoveAds });

        public static bool IsKnown(string productId) => All.Contains(productId);
    }

    public static partial class Catalog
    {
        static IReadOnlyList<Pack> packs;
        static IReadOnlyList<Season> seasons;
        static Dictionary<string, Illusion> byId;

        /// <summary>Newest first.</summary>
        public static IReadOnlyList<Season> Seasons
        {
            get { Build(); return seasons; }
        }

        /// <summary>The free packs, then each season's packs, newest season first.</summary>
        public static IReadOnlyList<Pack> Packs
        {
            get { Build(); return packs; }
        }

        public static IEnumerable<Illusion> AllIllusions => Packs.SelectMany(p => p.Illusions);

        public static Illusion Find(string id)
        {
            Build();
            return id != null && byId.TryGetValue(id, out var illusion) ? illusion : null;
        }

        static void Build()
        {
            if (packs != null) return;
            var newestFirst = DefineSeasons().OrderByDescending(s => s.Number).ToList();
            var built = DefineFreePacks().Concat(newestFirst.SelectMany(s => s.Packs)).ToList();
            byId = built.SelectMany(p => p.Illusions).ToDictionary(i => i.Id);
            seasons = newestFirst;
            packs = built;
        }

        static Season MakeSeason(int number, params Pack[] packs)
        {
            var season = new Season { Number = number, Packs = packs };
            foreach (var pack in packs) pack.Season = season;
            return season;
        }

        static Pack Free(string id, string title, string tagline, params Illusion[] illusions) =>
            Make(id, title, tagline, null, illusions);

        static Pack Paid(string id, string title, string tagline, params Illusion[] illusions) =>
            Make(id, title, tagline, Products.ForPack(id), illusions);

        static Pack Make(string id, string title, string tagline, string productId, Illusion[] illusions)
        {
            var pack = new Pack { Id = id, Title = title, Tagline = tagline, ProductId = productId, Illusions = illusions };
            foreach (var illusion in illusions) illusion.Pack = pack;
            return pack;
        }

        static Illusion I(string id, string title, string tip) => new Illusion { Id = id, Title = title, Tip = tip };

        static Illusion Classic(int n, string title, float speed = 1f) => new Illusion
        {
            Id = "Classic" + n, Title = title, Tip = "One of the originals.", Scene = "Trip" + n, Variant = n, SceneSpeed = speed
        };
    }
}
