namespace KI
{
    public static partial class Catalog
    {
        static Pack[] Define() => new[]
        {
            Free("firstsight", "First Sight", "Six easy ways to fool your eyes",
                I("ExpandingRings", "Expanding Rings", "Stare at the centre, then look at your hand."),
                I("HypnoSpiral", "Hypno Spiral", "Watch the middle for 20 seconds, then look away."),
                I("CafeWall", "Cafe Wall", "The grey lines are perfectly level."),
                I("PulseGrid", "Pulse Grid", "The dots never move. They only change size."),
                I("ColorTunnel", "Color Tunnel", "You are not falling. Probably."),
                I("MirrorBloom", "Mirror Bloom", "One pattern, reflected twelve times.")),

            Free("classics", "Classics", "The original seven",
                Classic(1, "Trio"), Classic(2, "Counterspin"), Classic(3, "Color Field"), Classic(4, "Diamond Field"),
                Classic(5, "Shape Shift"), Classic(6, "Color Pulse"), Classic(7, "Green Diamonds")),

            Paid("opart", "Op Art", "Black, white and impossible to hold still",
                I("BulgingChecker", "Bulging Checker", "The screen is flat. Check with a finger."),
                I("RippleSheet", "Ripple Sheet", "Follow a single stripe from edge to edge."),
                I("MoireTwins", "Moire Twins", "Two sets of plain circles make everything you see."),
                I("ZebraVortex", "Zebra Vortex", "Relax your focus and let it turn."),
                I("TumblingBlocks", "Tumbling Blocks", "Are the cubes facing up or down? Wait for the flip."),
                I("BreathingSquares", "Breathing Squares", "Eighteen squares and no curves.")),

            Paid("neon", "Neon Kaleidoscope", "Electric mirrors and glowing glass",
                I("NeonMandala", "Neon Mandala", "Eight mirrors, four rings of light."),
                I("GlassShards", "Glass Shards", "Stained glass that never settles."),
                I("LaserLace", "Laser Lace", "Follow one thread through the weave."),
                I("PrismPetals", "Prism Petals", "Each outline blooms at its own pace."),
                I("ElectricSnow", "Electric Snow", "The same fold, repeated at every size."),
                I("PlasmaMirror", "Plasma Mirror", "Look for faces. You will find them.")),

            Paid("deepspace", "Deep Space", "Leave the planet for a while",
                I("WarpDrive", "Warp Drive", "Look at the centre and feel yourself move."),
                I("NebulaDrift", "Nebula Drift", "Let your mind find shapes in the clouds."),
                I("BlackHole", "Black Hole", "Light bends around the shadow."),
                I("OrbitRings", "Orbit Rings", "Flat ellipses that read as deep orbits."),
                I("PulsarWaves", "Pulsar Waves", "Flat lines become a mountain range."),
                I("GalaxySpin", "Galaxy Spin", "Two arms, billions of suns.")),

            Paid("ocean", "Ocean Trance", "Slow water for a slow mind",
                I("Caustics", "Caustics", "Sunlight seen from the sea floor."),
                I("JellyPulse", "Jelly Pulse", "Breathe along with them."),
                I("DeepSwell", "Deep Swell", "Eleven waves, each at its own speed."),
                I("BubbleRise", "Bubble Rise", "Look down and the bubbles sink."),
                I("CoralMaze", "Coral Maze", "Which colour is the background?"),
                I("Whirlpool", "Whirlpool", "Keep your eyes on the calm centre.")),

            Paid("sacred", "Sacred Geometry", "Ancient patterns in motion",
                I("FlowerOfLife", "Flower of Life", "Only circles, yet you see petals."),
                I("GoldenSpiral", "Golden Spiral", "Count the arms clockwise, then the other way."),
                I("MetatronsWeb", "Metatron's Web", "Find the cube hidden inside."),
                I("StarLattice", "Star Lattice", "See the stars, then see the tiles."),
                I("InfiniteTriangles", "Infinite Triangles", "It zooms forever and gets nowhere."),
                I("RosetteGears", "Rosette Gears", "Neighbouring rings turn opposite ways.")),

            Paid("fractals", "Infinite Fractals", "Detail all the way down",
                I("JuliaMorph", "Julia Morph", "One equation, slowly changing its mind."),
                I("MandelDive", "Mandelbrot Dive", "The deeper you go, the more there is."),
                I("StarForge", "Star Forge", "Folded space, folded again."),
                I("Apollonian", "Apollonian Foam", "Circles fill every gap between circles."),
                I("EmberShip", "Ember Ship", "A real fractal called the Burning Ship."),
                I("NewtonBasins", "Newton's Basins", "Every border touches all three colours.")),

            Paid("stills", "Moving Stills", "Nothing here moves. Really.",
                I("RotatingSnakes", "Rotating Wheels", "This is a still image. Let your eyes wander."),
                I("ScintillatingGrid", "Scintillating Grid", "The dark dots are not there. Try to catch one."),
                I("FloatingDisc", "Floating Disc", "Shake your head gently and the disc slides."),
                I("TwistedCircles", "Twisted Circles", "Four perfect circles. Trace one to check."),
                I("DriftingLeaves", "Drifting Leaves", "Read this line and the leaves ripple."),
                I("GhostTriangles", "Ghost Star", "There is no star. Your brain draws it.")),

            Paid("synthwave", "Synthwave", "Midnight drive, 1985",
                I("NeonHighway", "Neon Highway", "The road moves. You sit still."),
                I("VectorTunnel", "Vector Tunnel", "Are you going in, or is it coming out?"),
                I("ArcadePlasma", "Arcade Plasma", "Squint and the pixels melt away."),
                I("PixelRain", "Pixel Rain", "Nothing falls. Lights just take turns."),
                I("LaserFan", "Laser Fan", "Best with the lights off."),
                I("ChromeHexes", "Chrome Hexes", "Flat color, convincing metal.")),

            Paid("garden", "Garden Bloom", "Nature does illusions too",
                I("PetalStorm", "Petal Storm", "Layers turn against each other."),
                I("Sunflower", "Sunflower", "The seeds follow the golden angle."),
                I("FernUnfurl", "Fern Unfurl", "Watch one curl tighten."),
                I("ButterflyMirror", "Butterfly Mirror", "Half a butterfly and one mirror."),
                I("MossCells", "Moss Cells", "Bumps on a flat screen."),
                I("DandelionDrift", "Dandelion Drift", "Make a wish.")),

            Paid("frost", "Winter Frost", "Cold light and falling snow",
                I("Snowflake", "Snowflake", "It never makes the same flake twice in a row."),
                I("AuroraVeil", "Aurora Veil", "Curtains of light with no curtain."),
                I("IceCrystals", "Ice Crystals", "Twelve reflections of one frozen pane."),
                I("SnowDepth", "Snow Depth", "Eight flat layers feel like a deep sky."),
                I("FrozenRings", "Frozen Rings", "Circles become hexagons and back."),
                I("NorthernMandala", "Northern Mandala", "Diamonds of northern light.")),

            Paid("haunted", "Haunted Halls", "Spooky fun, no jump scares",
                I("WatchingEyes", "Watching Eyes", "They are flat. They still follow you."),
                I("SpiderSilk", "Spider Silk", "Stare at the middle and get pulled in."),
                I("GhostParade", "Ghost Parade", "Bigger ghosts feel closer."),
                I("PumpkinSpiral", "Pumpkin Spiral", "Pumpkins all the way down."),
                I("HauntedHall", "Haunted Hall", "The hallway never ends."),
                I("WitchesBrew", "Witch's Brew", "Look for faces in the swirls.")),

            Paid("candy", "Candy Pop", "Sugar for your eyes",
                I("LollipopSwirl", "Lollipop Swirl", "Watch one, then see which way its neighbor turns."),
                I("GumdropWaves", "Gumdrop Waves", "Rows of flat shapes make a deep pile."),
                I("CandyStripes", "Candy Stripes", "Peppermint with twelve mirrors."),
                I("JellyBeans", "Jelly Beans", "Half turn left, half turn right."),
                I("BubblegumPop", "Bubblegum Pop", "Growing feels like floating closer."),
                I("SprinkleSpin", "Sprinkle Spin", "Every ring of sprinkles turns its own way."))
        };
    }
}
