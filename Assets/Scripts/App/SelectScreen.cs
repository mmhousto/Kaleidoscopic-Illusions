using System;
using System.Collections.Generic;
using System.Linq;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace KI
{
    /// <summary>The illusion select screen: every pack, with its illusions as tiles.</summary>
    sealed class SelectScreen : MonoBehaviour
    {
        const float Margin = 40;
        const float Gap = 24;
        const float TileWidth = 280;
        const float HeaderHeight = 170;
        const float BannerHeight = 190;
        const int ThumbnailsPerFrame = 2;

        sealed class Tile
        {
            public Illusion Illusion;
            public RawImage Image;
            public RenderTexture Texture;
            public GameObject Lock;
        }

        sealed class Section
        {
            public Pack Pack;
            public GridLayoutGroup Grid;
            public LayoutElement GridSize;
            public TextMeshProUGUI Status;
            public GameObject Actions;
            public Button Buy;
            public Button Watch;
        }

        sealed class PassCard
        {
            public Season Season;
            public GameObject Card;
            public Button Pass;
            public Button Ultimate;
        }

        readonly List<Tile> tiles = new List<Tile>();
        readonly List<Section> sections = new List<Section>();
        App app;
        RectTransform scrollArea;
        RectTransform content;
        readonly List<PassCard> passes = new List<PassCard>();
        Tile daily;
        TextMeshProUGUI dailyTitle;
        int nextThumbnail;
        float laidOutWidth;
        bool bannerVisible;

        public static SelectScreen Create(App app, Transform parent)
        {
            var root = Ui.Panel("Select screen", parent, Ui.Background, false).Stretch();
            var screen = root.gameObject.AddComponent<SelectScreen>();
            screen.app = app;
            screen.Build(root);
            return screen;
        }

        void Build(RectTransform root)
        {
            var header = Ui.Rect("Header", root);
            header.anchorMin = new Vector2(0, 1);
            header.anchorMax = Vector2.one;
            header.pivot = new Vector2(0.5f, 1);
            header.sizeDelta = new Vector2(0, HeaderHeight);
            var title = Ui.Label("Kaleidoscopic Illusions", header, 58, Ui.Text, TextAlignmentOptions.Left, true);
            title.rectTransform.Stretch(Margin, 0, 290, 0);
            title.enableAutoSizing = true;
            title.fontSizeMin = 34;
            title.fontSizeMax = 58;
            var settings = Ui.TextButton("Settings", "Settings", header, Ui.Button, app.OpenSettings);
            var settingsRect = (RectTransform)settings.transform;
            settingsRect.anchorMin = settingsRect.anchorMax = settingsRect.pivot = new Vector2(1, 0.5f);
            settingsRect.sizeDelta = new Vector2(220, 92);
            settingsRect.anchoredPosition = new Vector2(-Margin, 0);

            scrollArea = Ui.Rect("Packs", root).Stretch(0, 0, 0, HeaderHeight);
            scrollArea.gameObject.AddComponent<RectMask2D>();
            scrollArea.gameObject.AddComponent<Image>().color = Color.clear; // catches drags between tiles
            var scroll = scrollArea.gameObject.AddComponent<ScrollRect>();
            scroll.horizontal = false;
            scroll.scrollSensitivity = 60;

            content = Ui.Rect("Content", scrollArea);
            content.anchorMin = new Vector2(0, 1);
            content.anchorMax = Vector2.one;
            content.pivot = new Vector2(0.5f, 1);
            content.sizeDelta = Vector2.zero;
            content.Column(56, (int)Margin);
            content.gameObject.AddComponent<ContentSizeFitter>().verticalFit = ContentSizeFitter.FitMode.PreferredSize;
            scroll.content = content;
            scroll.viewport = scrollArea;

            // The newest pass leads; older ones sit above their own packs.
            BuildPassCard(Catalog.Seasons[0]);
            BuildDailyCard();
            foreach (var pack in Catalog.Packs.Where(p => p.IsFree)) BuildSection(pack);
            foreach (var season in Catalog.Seasons)
            {
                Ui.Label(season.Title, content, 64, Ui.Text, TextAlignmentOptions.Left, true);
                if (season != Catalog.Seasons[0]) BuildPassCard(season);
                foreach (var pack in season.Packs) BuildSection(pack);
            }
            Refresh();
        }

        void BuildPassCard(Season season)
        {
            var card = Ui.Panel(season.Title + " Pass", content, Ui.Card);
            card.Column(18, 36);
            Ui.Label(season.Title + " Pass", card, 48, Ui.Text, TextAlignmentOptions.Left, true);
            Ui.Label($"All {season.Packs.Count} {season.Title} packs, {season.IllusionCount} illusions. Pay once, keep them forever.", card, 34, Ui.Dim);
            var buttons = Ui.Row("Buttons", card);
            passes.Add(new PassCard
            {
                Season = season,
                Card = card.gameObject,
                Pass = Ui.TextButton("Buy season " + season.Number, "", buttons, Ui.Button, () => app.Buy(season.PassId)),
                Ultimate = Ui.TextButton("Buy ultimate " + season.Number, "", buttons, Ui.Accent, () => app.Buy(season.UltimateId))
            });
        }

        void BuildDailyCard()
        {
            var card = Ui.Panel("Daily illusion", content, Ui.Card);
            var row = card.gameObject.AddComponent<HorizontalLayoutGroup>();
            row.padding = new RectOffset(28, 28, 28, 28);
            row.spacing = 32;
            row.childControlWidth = row.childControlHeight = true;
            row.childForceExpandWidth = false;
            var holder = Ui.Rect("Preview", card);
            var size = holder.gameObject.AddComponent<LayoutElement>();
            size.preferredWidth = size.minWidth = 180;
            size.preferredHeight = 240;
            daily = new Tile { Image = holder.gameObject.AddComponent<RawImage>() };
            var words = Ui.Rect("Words", card);
            words.Column(12, 0).childAlignment = TextAnchor.MiddleLeft;
            words.gameObject.AddComponent<LayoutElement>().flexibleWidth = 1;
            Ui.Label("Today's free illusion", words, 34, Ui.Dim);
            dailyTitle = Ui.Label("", words, 46, Ui.Text, TextAlignmentOptions.Left, true);
            Ui.TextButton("Play daily", "Play", words, Ui.Button, () => app.Open(daily.Illusion));
        }

        void BuildSection(Pack pack)
        {
            var section = new Section { Pack = pack };
            var root = Ui.Rect(pack.Title, content);
            root.Column(14, 0);
            Ui.Label(pack.Title, root, 50, Ui.Text, TextAlignmentOptions.Left, true);
            Ui.Label(pack.Tagline, root, 34, Ui.Dim);
            section.Status = Ui.Label("", root, 32, Ui.Text);

            if (!pack.IsFree)
            {
                var actions = Ui.Row("Actions", root);
                section.Actions = actions.gameObject;
                section.Buy = Ui.TextButton("Buy " + pack.Id, "", actions, Ui.Accent, () => app.Buy(pack.ProductId));
                section.Watch = Ui.TextButton("Watch " + pack.Id, "", actions, Ui.Button, () => app.WatchAdFor(pack));
            }

            var grid = Ui.Rect("Tiles", root);
            section.GridSize = grid.gameObject.AddComponent<LayoutElement>();
            section.Grid = grid.gameObject.AddComponent<GridLayoutGroup>();
            section.Grid.spacing = new Vector2(Gap, Gap);
            foreach (var illusion in pack.Illusions) tiles.Add(BuildTile(illusion, grid));
            sections.Add(section);
        }

        Tile BuildTile(Illusion illusion, Transform parent)
        {
            var root = Ui.Panel(illusion.Id, parent, Ui.Card);
            root.gameObject.AddComponent<Button>().onClick.AddListener(() => app.Open(illusion));
            var image = Ui.Rect("Picture", root).Stretch(10, 92, 10, 10).gameObject.AddComponent<RawImage>();
            image.color = Ui.Card;
            image.raycastTarget = false;
            var title = Ui.Label(illusion.Title, root, 30, Ui.Text, TextAlignmentOptions.Center);
            var rect = title.rectTransform;
            rect.anchorMin = Vector2.zero;
            rect.anchorMax = new Vector2(1, 0);
            rect.pivot = new Vector2(0.5f, 0);
            rect.offsetMin = new Vector2(12, 6);
            rect.offsetMax = new Vector2(-12, 88);
            title.enableAutoSizing = true;
            title.fontSizeMin = 22;
            title.fontSizeMax = 30;

            var tag = Ui.Panel("Locked", root, new Color(0.04f, 0.03f, 0.09f, 0.88f));
            tag.anchorMin = tag.anchorMax = tag.pivot = Vector2.one;
            tag.sizeDelta = new Vector2(138, 52);
            tag.anchoredPosition = new Vector2(-20, -20);
            tag.GetComponent<Image>().raycastTarget = false;
            Ui.Label("Locked", tag, 28, Ui.Text, TextAlignmentOptions.Center).rectTransform.Stretch();
            return new Tile { Illusion = illusion, Image = image, Lock = tag.gameObject };
        }

        public void Refresh()
        {
            var owned = app.Entitlements;

            foreach (var pass in passes)
            {
                pass.Card.SetActive(!owned.OwnsSeason(pass.Season));
                pass.Ultimate.gameObject.SetActive(!owned.AdsRemoved);
                app.ShowPrice(pass.Pass, "Get the pass", pass.Season.PassId);
                app.ShowPrice(pass.Ultimate, "Pass + no ads", pass.Season.UltimateId);
            }

            var today = owned.DailyIllusion;
            if (daily.Illusion != today)
            {
                daily.Illusion = today;
                dailyTitle.text = today.Title;
                DrawThumbnail(daily);
            }

            foreach (var section in sections)
            {
                var pack = section.Pack;
                var rental = owned.RentalRemaining(pack);
                var ownsPack = owned.OwnsPack(pack);
                section.Status.text = pack.IsFree ? "Free"
                    : ownsPack ? "Unlocked"
                    : rental > TimeSpan.Zero ? $"Unlocked for {Math.Ceiling(rental.TotalMinutes)} more min"
                    : $"{pack.Illusions.Count} illusions";
                if (pack.IsFree) continue;
                section.Actions.SetActive(!ownsPack);
                app.ShowPrice(section.Buy, "Unlock", pack.ProductId);
                app.ShowWatchAd(section.Watch, pack);
            }

            foreach (var tile in tiles) tile.Lock.SetActive(!owned.CanOpen(tile.Illusion));
        }

        public void SetBannerVisible(bool visible)
        {
            bannerVisible = visible;
            scrollArea.offsetMin = new Vector2(0, bannerVisible ? BannerHeight : 0);
        }

        void OnEnable()
        {
            if (app != null) Refresh();
        }

        void Update()
        {
            var width = content.rect.width;
            if (width > 1 && !Mathf.Approximately(width, laidOutWidth)) LayOut(width);

            for (var i = 0; i < ThumbnailsPerFrame && nextThumbnail < tiles.Count; i++)
                DrawThumbnail(tiles[nextThumbnail++]);
        }

        void LayOut(float width)
        {
            laidOutWidth = width;
            var usable = width - Margin * 2;
            var columns = Mathf.Max(2, Mathf.FloorToInt((usable + Gap) / (TileWidth + Gap)));
            if (columns > 3) columns = columns < 6 ? 3 : 6; // packs of six fill their rows
            var tileWidth = (usable - Gap * (columns - 1)) / columns;
            var tile = new Vector2(tileWidth, tileWidth * 4 / 3 + 82);
            foreach (var section in sections)
            {
                var rows = Mathf.CeilToInt(section.Pack.Illusions.Count / (float)columns);
                section.Grid.cellSize = tile;
                section.Grid.constraint = GridLayoutGroup.Constraint.FixedColumnCount;
                section.Grid.constraintCount = columns;
                section.GridSize.preferredHeight = rows * tile.y + (rows - 1) * Gap;
            }
        }

        static void DrawThumbnail(Tile tile)
        {
            if (tile.Texture == null) tile.Texture = new RenderTexture(330, 440, 0);
            IllusionView.RenderStill(tile.Illusion, tile.Texture);
            tile.Image.texture = tile.Texture;
            tile.Image.color = Color.white;
        }

        // The system may discard render textures while the app is in the background.
        void OnApplicationFocus(bool focused)
        {
            if (!focused) return;
            nextThumbnail = 0;
            if (daily?.Illusion != null) DrawThumbnail(daily);
        }

        void OnDestroy()
        {
            tiles.Add(daily);
            foreach (var tile in tiles)
                if (tile?.Texture != null) { tile.Texture.Release(); Destroy(tile.Texture); }
        }
    }
}
