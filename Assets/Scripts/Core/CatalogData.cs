namespace KI
{
    public static partial class Catalog
    {
        static Pack[] DefineFreePacks() => new[]
        {
            Free("firstsight", "First Sight", "Six easy ways to fool your eyes",
                I("ExpandingRings", "Expanding Rings", "Stare at the centre, then look at your hand."),
                I("HypnoSpiral", "Hypno Spiral", "Watch the middle for 20 seconds, then look away."),
                I("CafeWall", "Cafe Wall", "The grey lines are perfectly level."),
                I("PulseGrid", "Pulse Grid", "The dots never move. They only change size."),
                I("ColorTunnel", "Color Tunnel", "You are not falling. Probably."),
                I("MirrorBloom", "Mirror Bloom", "One pattern, reflected twelve times.")),

            Free("classics", "Classics", "The original seven",
                Classic(1, "Ring Trio", 0.1f), Classic(2, "Ring Field", 0.2f), Classic(3, "Rainbow Rings", 0.08f), Classic(4, "Diamond Field", 0.15f),
                Classic(5, "Square Maze"), Classic(6, "Giant Diamonds"), Classic(7, "Diamond Quilt"))
        };

        /// <summary>To release a season, add its file next to Season1.cs and list it here.</summary>
        static Season[] DefineSeasons() => new[] { Season1() };
    }
}
