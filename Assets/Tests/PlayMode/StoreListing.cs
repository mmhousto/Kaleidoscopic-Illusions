using System;
using System.Collections;
using System.IO;
using System.Linq;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.TestTools;
using UnityEngine.UI;

namespace KI.Tests
{
    /// <summary>
    /// Captures the app for the App Store listing. Only runs when KI_LISTING is
    /// set, because it takes minutes and checks nothing.
    /// </summary>
    public sealed partial class AppTests
    {
        const string ListingFolder = "test-results/listing";
        const int PreviewFps = 30;

        [UnityTest, Timeout(1800000)]
        public IEnumerator ListingScreens()
        {
            yield return StartListing();
            var sizes = new[]
            {
                ("iphone", 1206, 2622), ("duo-outer", 1398, 2034), ("duo-inner", 2007, 2853), ("ipad", 2064, 2752)
            };
            foreach (var (device, width, height) in sizes)
            {
                using var stage = new Stage(width, height);
                App.OpenMenu();
                var scroll = App.GetComponentInChildren<ScrollRect>();
                scroll.verticalNormalizedPosition = 1;
                yield return Frames(6);
                stage.Save($"{device}-menu");
                foreach (var id in new[] { "HypnoSpiral", "LaserLace", "RotatingSnakes", "NeonHighway", "GalaxySpin", "MandelDive", "RubyRose" })
                {
                    App.Open(Catalog.Find(id));
                    yield return Frames(4);
                    stage.Save($"{device}-{id}");
                }
                App.OpenMenu();
                App.OpenSettings();
                yield return Frames(6);
                stage.Save($"{device}-settings");
                yield return Click("Close");
            }
        }

        [UnityTest, Timeout(3000000)]
        public IEnumerator ListingPreview()
        {
            yield return StartListing();
            foreach (var (name, width, height) in new[] { ("iphone", 886, 1920), ("ipad", 1200, 1600) })
            {
                using var stage = new Stage(width, height);
                var film = new Film { Stage = stage, Folder = $"preview-{name}" };
                App.OpenMenu();
                yield return Frames(6);

                App.Open(Catalog.Find("HypnoSpiral"));
                HideControls();
                yield return Frames(2);
                yield return film.Record(3f);

                App.OpenMenu();
                var scroll = App.GetComponentInChildren<ScrollRect>();
                scroll.verticalNormalizedPosition = 1;
                yield return Frames(2);
                yield return film.Record(4.5f, t => scroll.verticalNormalizedPosition = 1 - 0.3f * Mathf.SmoothStep(0, 1, t));

                foreach (var id in new[] { "LaserLace", "RotatingSnakes", "NeonHighway", "GalaxySpin", "MandelDive" })
                {
                    App.Open(Catalog.Find(id));
                    yield return Frames(1);
                    yield return film.Record(1f);
                    HideControls();
                    yield return film.Record(2.4f);
                }
            }
        }

        static IEnumerator StartListing()
        {
            if (string.IsNullOrEmpty(Environment.GetEnvironmentVariable("KI_LISTING"))) Assert.Ignore("Set KI_LISTING to capture the listing");
            App.RecordingFrame = 1f / PreviewFps;
            yield return PassFirstRun();
            // App Store pictures may not show prices, so nothing is left to sell.
            yield return Click("Buy ultimate 1");
            yield return new WaitForSecondsRealtime(5); // the thank-you message, and the menu tiles
        }

        static IEnumerator Frames(int count)
        {
            for (var i = 0; i < count; i++) yield return null;
        }

        static void HideControls()
        {
            var player = App.GetComponentsInChildren<Transform>().Single(t => t.name == "Player").gameObject;
            ExecuteEvents.Execute(player, new PointerEventData(EventSystem.current), ExecuteEvents.pointerClickHandler);
        }

        sealed class Film
        {
            public Stage Stage;
            public string Folder;
            int frame;

            public IEnumerator Record(float seconds, Action<float> each = null)
            {
                var count = Mathf.RoundToInt(seconds * PreviewFps);
                for (var i = 0; i < count; i++)
                {
                    each?.Invoke(i / (count - 1f));
                    yield return null;
                    Stage.Save($"{Folder}/{frame++:0000}");
                }
            }
        }

        /// <summary>Shows the interface at an exact size, off screen.</summary>
        sealed class Stage : IDisposable
        {
            readonly RenderTexture target;
            readonly Texture2D picture;
            readonly Camera camera;
            readonly Canvas canvas;

            public Stage(int width, int height)
            {
                target = new RenderTexture(width, height, 24);
                picture = new Texture2D(width, height, TextureFormat.RGB24, false);
                camera = Camera.main != null ? Camera.main : new GameObject("Stage").AddComponent<Camera>();
                camera.targetTexture = target;
                canvas = App.GetComponentInChildren<Canvas>();
                canvas.renderMode = RenderMode.ScreenSpaceCamera;
                canvas.worldCamera = camera;
                canvas.planeDistance = camera.nearClipPlane + 0.1f;
            }

            public void Save(string name)
            {
                camera.Render();
                var previous = RenderTexture.active;
                RenderTexture.active = target;
                picture.ReadPixels(new Rect(0, 0, target.width, target.height), 0, 0);
                RenderTexture.active = previous;
                var path = $"{ListingFolder}/{name}.jpg";
                Directory.CreateDirectory(Path.GetDirectoryName(path));
                File.WriteAllBytes(path, picture.EncodeToJPG(95));
            }

            public void Dispose()
            {
                camera.targetTexture = null;
                canvas.renderMode = RenderMode.ScreenSpaceOverlay;
                UnityEngine.Object.Destroy(target);
                UnityEngine.Object.Destroy(picture);
            }
        }
    }
}
