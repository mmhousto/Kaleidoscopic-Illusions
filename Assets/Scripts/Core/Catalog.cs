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
        public IReadOnlyList<Illusion> Illusions;

        public bool IsFree => ProductId == null;
    }

    /// <summary>
    /// Every store product. IDs are permanent once created in App Store Connect
    /// or Play Console, so never rename one.
    /// </summary>
    public static class Products
    {
        const string Prefix = "com.morganhouston.kaleidoscopicillusions.";

        public const string RemoveAds = Prefix + "removeads";
        public const string AllPacks = Prefix + "allpacks";
        public const string Ultimate = Prefix + "ultimate";

        public static string ForPack(string packId) => Prefix + "pack." + packId;

        public static IEnumerable<string> All =>
            Catalog.Packs.Where(p => !p.IsFree).Select(p => p.ProductId)
                .Concat(new[] { AllPacks, RemoveAds, Ultimate });

        public static bool IsKnown(string productId) => All.Contains(productId);
    }

    public static partial class Catalog
    {
        static IReadOnlyList<Pack> packs;
        static Dictionary<string, Illusion> byId;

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
            var built = Define();
            byId = built.SelectMany(p => p.Illusions).ToDictionary(i => i.Id);
            packs = built;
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
