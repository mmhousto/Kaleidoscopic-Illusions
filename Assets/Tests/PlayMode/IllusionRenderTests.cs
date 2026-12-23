using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace KI.Tests
{
    /// <summary>Renders every shader illusion for real and checks it is visible and safe to watch.</summary>
    public sealed class IllusionRenderTests
    {
        const int Width = 37, Height = 65, FramesPerSecond = 20, Seconds = 3;
        // WCAG 2.3.1: at most three flashes (six opposing changes) in any second,
        // measured over a much smaller share of the picture than WCAG allows.
        const int MostSwingsPerSecond = 6;
        const float LargestFlashingArea = 0.03f;

        static IEnumerable<string> ShaderIllusions => Catalog.AllIllusions.Where(i => i.Scene == null).Select(i => i.Id);

        [Test]
        public void IsVisible([ValueSource(nameof(ShaderIllusions))] string id)
        {
            if (SystemInfo.graphicsDeviceType == GraphicsDeviceType.Null) Assert.Ignore("No graphics device");
            // Large enough that thin grid lines cannot fall between the pixels.
            var target = new RenderTexture(181, 317, 0);
            var readback = new Texture2D(181, 317, TextureFormat.RGBA32, false);
            IllusionView.RenderStill(Catalog.Find(id), target);
            RenderTexture.active = target;
            readback.ReadPixels(new Rect(0, 0, 181, 317), 0, 0);
            RenderTexture.active = null;
            var brightness = readback.GetPixels32().Select(c => c.r + c.g + c.b).ToList();
            Object.Destroy(target);
            Object.Destroy(readback);
            Assert.That(brightness.Max() - brightness.Min(), Is.GreaterThan(100), "The picture is blank");
        }

        [Test]
        public void DoesNotFlash([ValueSource(nameof(ShaderIllusions))] string id)
        {
            if (SystemInfo.graphicsDeviceType == GraphicsDeviceType.Null) Assert.Ignore("No graphics device");
            var illusion = Catalog.Find(id);
            var target = new RenderTexture(Width, Height, 0);
            var readback = new Texture2D(Width, Height, TextureFormat.RGBA32, false);
            var frames = new List<float[]>();
            for (var f = 0; f < FramesPerSecond * Seconds; f++)
            {
                IllusionView.RenderStill(illusion, target, 20 + f / (float)FramesPerSecond);
                RenderTexture.active = target;
                readback.ReadPixels(new Rect(0, 0, Width, Height), 0, 0);
                frames.Add(readback.GetPixels32().Select(Luminance).ToArray());
            }
            RenderTexture.active = null;
            Object.Destroy(target);
            Object.Destroy(readback);

            Assert.That(FlashingArea(frames), Is.LessThanOrEqualTo(LargestFlashingArea), "Flashes too fast");
        }

        [UnityTest]
        public IEnumerator ClassicSceneDoesNotFlash([Values(1, 2, 3, 4, 5, 6, 7)] int number)
        {
            if (SystemInfo.graphicsDeviceType == GraphicsDeviceType.Null) Assert.Ignore("No graphics device");
            const int scale = 6; // sample a sharp picture, so thin lines do not alias into false flashes
            Time.captureDeltaTime = 1f / FramesPerSecond;
            Time.timeScale = Catalog.Find("Classic" + number).SceneSpeed;
            Random.InitState(number); // the scenes pick random colors
            SceneManager.LoadScene("Trip" + number);
            yield return null;
            yield return null;
            var camera = Camera.main != null ? Camera.main : Object.FindAnyObjectByType<Camera>();
            var target = new RenderTexture(Width * scale, Height * scale, 24);
            var readback = new Texture2D(target.width, target.height, TextureFormat.RGBA32, false);
            camera.targetTexture = target;
            var frames = new List<float[]>();
            for (var f = 0; f < FramesPerSecond * Seconds; f++)
            {
                yield return null;
                camera.Render();
                RenderTexture.active = target;
                readback.ReadPixels(new Rect(0, 0, target.width, target.height), 0, 0);
                var pixels = readback.GetPixels32();
                var frame = new float[Width * Height];
                for (var y = 0; y < Height; y++)
                    for (var x = 0; x < Width; x++)
                        frame[y * Width + x] = Luminance(pixels[(y * target.width + x) * scale]);
                frames.Add(frame);
            }
            RenderTexture.active = null;
            camera.targetTexture = null;
            Object.Destroy(target);
            Object.Destroy(readback);
            Time.captureDeltaTime = 0f;
            Time.timeScale = 1f;
            Assert.That(frames.Max(f => f.Max()), Is.GreaterThan(0.01f), "The picture is blank");
            Assert.That(FlashingArea(frames), Is.LessThanOrEqualTo(LargestFlashingArea), "Flashes too fast");
        }

        static float Luminance(Color32 color)
        {
            var linear = ((Color)color).linear;
            return 0.2126f * linear.r + 0.7152f * linear.g + 0.0722f * linear.b;
        }

        [Test]
        public void FlashDetectorCatchesAStrobe()
        {
            var strobe = Enumerable.Range(0, 60).Select(f => new[] { f / 2 % 2 == 0 ? 0f : 1f }).ToList();
            var slowFade = Enumerable.Range(0, 60).Select(f => new[] { 0.5f + 0.5f * Mathf.Sin(f * 0.1f) }).ToList();
            Assert.That(FlashingArea(strobe), Is.EqualTo(1f));
            Assert.That(FlashingArea(slowFade), Is.EqualTo(0f));
        }

        [Test]
        public void ContactSheets()
        {
            if (SystemInfo.graphicsDeviceType == GraphicsDeviceType.Null) Assert.Ignore("No graphics device");
            const int w = 90, h = 150, columns = 12;
            var all = Catalog.AllIllusions.ToList();
            var rows = (all.Count + columns - 1) / columns;
            var sheet = new Texture2D(w * columns, h * rows, TextureFormat.RGB24, false);
            var target = new RenderTexture(w, h, 0);
            for (var i = 0; i < all.Count; i++)
            {
                IllusionView.RenderStill(all[i], target);
                RenderTexture.active = target;
                sheet.ReadPixels(new Rect(0, 0, w, h), i % columns * w, (rows - 1 - i / columns) * h);
            }
            RenderTexture.active = null;
            Directory.CreateDirectory("test-results/shots");
            File.WriteAllBytes("test-results/shots/0-all.jpg", sheet.EncodeToJPG(70));
            Object.Destroy(target);
            Object.Destroy(sheet);
        }

        /// <summary>Share of pixels whose brightness swings by 10% or more, too often, in any one second.</summary>
        static float FlashingArea(List<float[]> frames)
        {
            var pixels = frames[0].Length;
            var swings = new List<int>[pixels];
            for (var p = 0; p < pixels; p++)
            {
                swings[p] = new List<int>();
                float low = frames[0][p], high = low;
                var direction = 0;
                for (var f = 1; f < frames.Count; f++)
                {
                    var v = frames[f][p];
                    low = Mathf.Min(low, v);
                    high = Mathf.Max(high, v);
                    if (direction != 1 && v - low >= 0.1f && low < 0.8f) { direction = 1; high = v; low = v; swings[p].Add(f); }
                    else if (direction != -1 && high - v >= 0.1f && v < 0.8f) { direction = -1; high = v; low = v; swings[p].Add(f); }
                    else if (direction == 1 && v >= high) low = v;
                    else if (direction == -1 && v <= low) high = v;
                }
            }
            var worst = 0f;
            for (var start = 0; start + FramesPerSecond <= frames.Count; start += 5)
            {
                var from = start;
                var busy = swings.Count(s => s.Count(f => f >= from && f < from + FramesPerSecond) > MostSwingsPerSecond);
                worst = Mathf.Max(worst, busy / (float)pixels);
            }
            return worst;
        }
    }
}
