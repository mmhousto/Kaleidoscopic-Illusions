using System;
using System.Collections;
using System.IO;
using System.Linq;
using NUnit.Framework;
using TMPro;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;
using UnityEngine.UI;

namespace KI.Tests
{
    /// <summary>Plays through the real MainMenu scene with the simulated store and ads.</summary>
    public sealed partial class AppTests
    {
        static readonly string[] SaveKeys = { "ki.save", "ki.save.sig" };

        string[] developersSave;
        DateTime now;

        static App App => App.Instance;
        static SimulatedStore Store => (SimulatedStore)App.Store;
        static SimulatedAds Ads => (SimulatedAds)App.Ads;
        static Pack Neon => Catalog.Packs.First(p => p.Id == "neon");
        static Pack Ocean => Catalog.Packs.First(p => p.Id == "ocean");

        [UnitySetUp]
        public IEnumerator SetUp()
        {
            developersSave = SaveKeys.Select(k => PlayerPrefs.GetString(k, "")).ToArray();
            foreach (var key in SaveKeys) PlayerPrefs.DeleteKey(key);
            now = new DateTime(2026, 6, 1, 12, 0, 0, DateTimeKind.Utc);
            App.UtcNow = () => now;
            yield return Launch();
        }

        [UnityTearDown]
        public IEnumerator TearDown()
        {
            yield return Quit();
            App.UtcNow = () => DateTime.UtcNow;
            App.RecordingFrame = 0;
            for (var i = 0; i < SaveKeys.Length; i++) PlayerPrefs.SetString(SaveKeys[i], developersSave[i]);
            PlayerPrefs.Save();
        }

        static IEnumerator Launch()
        {
            SceneManager.LoadScene("MainMenu");
            yield return null;
            yield return null;
        }

        static IEnumerator Quit()
        {
            if (App != null) UnityEngine.Object.Destroy(App.gameObject);
            yield return null;
        }

        static Button Find(string name) =>
            App.GetComponentsInChildren<Button>().FirstOrDefault(b => b.name == name);

        static IEnumerator Click(string name)
        {
            var button = Find(name);
            Assert.That(button, Is.Not.Null, "No visible button called " + name);
            Assert.That(button.IsInteractable(), name + " is disabled");
            ExecuteEvents.Execute(button.gameObject, new PointerEventData(EventSystem.current), ExecuteEvents.pointerClickHandler);
            yield return null;
            yield return null;
        }

        static IEnumerator PassFirstRun()
        {
            yield return Click("Accept");
            yield return Click("Ads limited");
        }

        [UnityTest]
        public IEnumerator SafetyWarningComesBeforeEverythingAndIsRemembered()
        {
            Assert.That(Find("Accept"), Is.Not.Null);
            Assert.That(Ads.Started, Is.False);
            App.GoBack();
            yield return null;
            Assert.That(Find("Accept"), Is.Not.Null, "The warning must not be dismissed with Back");
            yield return PassFirstRun();
            Assert.That(Ads.Started);

            yield return Quit();
            yield return Launch();
            Assert.That(Find("Accept"), Is.Null);
            Assert.That(Ads.Started);
            Assert.That(App.Save.adConsent, Is.EqualTo(AdConsent.Limited));
        }

        [UnityTest]
        public IEnumerator GentleMotionSlowsEverything()
        {
            yield return Click("Accept gentle");
            yield return Click("Ads limited");
            Assert.That(App.Save.gentleMotion);
            Assert.That(Time.timeScale, Is.LessThan(0.5f));
            Assert.That(IllusionView.Speed, Is.LessThan(0.5f));
            yield return Click("Settings");
            yield return Click("Gentle motion");
            Assert.That(Time.timeScale, Is.EqualTo(1f));
        }

        [UnityTest]
        public IEnumerator MenuListsEveryIllusion()
        {
            yield return PassFirstRun();
            foreach (var illusion in Catalog.AllIllusions)
                Assert.That(Find(illusion.Id), Is.Not.Null, illusion.Id);
        }

        [UnityTest]
        public IEnumerator FreeIllusionPlaysAndControlsWork()
        {
            yield return PassFirstRun();
            yield return Click("ExpandingRings");
            Assert.That(App.Playing.Id, Is.EqualTo("ExpandingRings"));
            Assert.That(Ads.BannerWanted, Is.False, "No banner over an illusion");
            yield return Click("Next");
            Assert.That(App.Playing.Id, Is.EqualTo("HypnoSpiral"));
            yield return Click("Previous");
            Assert.That(App.Playing.Id, Is.EqualTo("ExpandingRings"));
            yield return Click("Menu");
            Assert.That(App.Playing, Is.Null);
            Assert.That(Ads.BannerWanted);
        }

        [UnityTest]
        public IEnumerator StepSkipsLockedIllusions()
        {
            yield return PassFirstRun();
            yield return Click("ExpandingRings");
            for (var i = 0; i < 20; i++)
            {
                App.Step(1);
                yield return null;
                Assert.That(App.Entitlements.CanOpen(App.Playing), App.Playing.Id);
            }
        }

        [UnityTest]
        public IEnumerator ClassicScenesPlayWithOneEventSystem()
        {
            yield return PassFirstRun();
            for (var n = 1; n <= 7; n++)
            {
                App.Open(Catalog.Find("Classic" + n));
                yield return null;
                yield return null;
                Assert.That(SceneManager.GetActiveScene().name, Is.EqualTo("Trip" + n));
                Assert.That(Time.timeScale, Is.EqualTo(App.Playing.SceneSpeed), "Classics run at their safe speed");
                Assert.That(UnityEngine.Object.FindObjectsByType<EventSystem>(FindObjectsInactive.Include), Has.Length.EqualTo(1));
            }
            yield return Click("Menu");
            yield return null;
            Assert.That(SceneManager.GetActiveScene().name, Is.EqualTo("MainMenu"));
            Assert.That(UnityEngine.Object.FindObjectsByType<App>(FindObjectsInactive.Include), Has.Length.EqualTo(1));
        }

        [UnityTest]
        public IEnumerator LockedIllusionOffersAndPurchaseOpensIt()
        {
            yield return PassFirstRun();
            yield return Click("NeonMandala");
            Assert.That(App.Playing, Is.Null);
            yield return Click("Buy pack");
            Assert.That(App.Entitlements.OwnsPack(Neon));
            Assert.That(App.Playing.Id, Is.EqualTo("NeonMandala"));

            yield return Quit();
            yield return Launch();
            Assert.That(App.Entitlements.OwnsPack(Neon), "Purchases survive a restart");
        }

        [UnityTest]
        public IEnumerator FailedPurchaseGrantsNothing()
        {
            yield return PassFirstRun();
            yield return Click("NeonMandala");
            foreach (var result in new[] { PurchaseResult.Cancelled, PurchaseResult.Failed, PurchaseResult.Pending })
            {
                Store.NextResult = result;
                yield return Click("Buy pack");
                Assert.That(App.Entitlements.OwnsPack(Neon), Is.False, result.ToString());
            }
        }

        [UnityTest]
        public IEnumerator RewardedAdLendsThePackThenExpires()
        {
            yield return PassFirstRun();
            yield return Click("Caustics");
            yield return Click("Watch ad");
            Assert.That(Ads.RewardedShown, Is.EqualTo(1));
            Assert.That(App.Playing.Id, Is.EqualTo("Caustics"));
            Assert.That(App.Entitlements.OwnsPack(Ocean), Is.False);
            App.OpenMenu();
            now = now.AddMinutes(31);
            yield return Click("Caustics");
            Assert.That(App.Playing, Is.Null);
            Assert.That(Find("Buy pack"), Is.Not.Null);
        }

        [UnityTest]
        public IEnumerator SkippedRewardedAdUnlocksNothing()
        {
            yield return PassFirstRun();
            Ads.Earn = false;
            yield return Click("Caustics");
            yield return Click("Watch ad");
            Assert.That(App.Entitlements.CanOpen(Ocean), Is.False);
            Assert.That(App.Playing, Is.Null);
        }

        [UnityTest]
        public IEnumerator RemoveAdsStopsBannersButKeepsRewardedAds()
        {
            yield return PassFirstRun();
            yield return Click("Settings");
            yield return Click("Remove ads");
            Assert.That(App.Entitlements.AdsRemoved);
            Assert.That(Ads.BannerWanted, Is.False);
            yield return Click("Close");
            Assert.That(Find("Watch neon"), Is.Not.Null);
        }

        [UnityTest]
        public IEnumerator SeasonUltimateUnlocksEverythingAndLeavesNothingToSell()
        {
            yield return PassFirstRun();
            yield return Click("Buy ultimate 1");
            Assert.That(Catalog.AllIllusions.All(App.Entitlements.CanOpen));
            Assert.That(Find("Buy ultimate 1"), Is.Null);
            Assert.That(App.GetComponentsInChildren<Button>().Any(b => b.name.StartsWith("Buy ") || b.name.StartsWith("Watch ")), Is.False);
        }

        [UnityTest]
        public IEnumerator SeasonPassFromAnOfferUnlocksTheWholeSeason()
        {
            yield return PassFirstRun();
            yield return Click("NeonMandala");
            yield return Click("Buy pass");
            Assert.That(App.Playing.Id, Is.EqualTo("NeonMandala"));
            Assert.That(App.Entitlements.OwnsSeason(Neon.Season));
            Assert.That(App.Entitlements.AdsRemoved, Is.False);
            yield return Click("Menu");
            Assert.That(Find("Buy season 1"), Is.Null);
            Assert.That(Ads.BannerWanted);
        }

        [UnityTest]
        public IEnumerator PassWithoutAdsIsNotOfferedOnceAdsAreRemoved()
        {
            yield return PassFirstRun();
            yield return Click("Settings");
            yield return Click("Remove ads");
            yield return Click("Close");
            Assert.That(Find("Buy season 1"), Is.Not.Null);
            Assert.That(Find("Buy ultimate 1"), Is.Null);
        }

        [UnityTest]
        public IEnumerator AdChoiceCanBeChangedLater()
        {
            yield return PassFirstRun();
            yield return Click("Settings");
            yield return Click("Ad choices");
            yield return Click("Ads personalized");
            Assert.That(App.Save.adConsent, Is.EqualTo(AdConsent.Personalized));
        }

        [UnityTest]
        public IEnumerator TextFitsItsButtons()
        {
            yield return PassFirstRun();
            Canvas.ForceUpdateCanvases();
            foreach (var label in App.GetComponentsInChildren<TextMeshProUGUI>())
            {
                label.ForceMeshUpdate();
                Assert.That(label.isTextOverflowing, Is.False, $"'{label.text}' overflows");
                Assert.That(label.textInfo.characterInfo.Take(label.textInfo.characterCount)
                    .All(c => c.character != '\u25A1'), $"'{label.text}' has a missing glyph");
            }
        }

        [UnityTest]
        public IEnumerator Screenshots()
        {
            yield return Screenshot("1-warning");
            yield return Click("Accept");
            yield return Screenshot("2-adchoice");
            yield return Click("Ads limited");
            for (var i = 0; i < 60; i++) yield return null;
            yield return Screenshot("3-menu");
            yield return Screenshot("3-menu-wide", 960, 540);
            var scroll = App.GetComponentInChildren<ScrollRect>();
            scroll.verticalNormalizedPosition = 0.8f;
            yield return Screenshot("4-packs");
            yield return Click("GalaxySpin");
            yield return Screenshot("5-offer");
            yield return Click("Close");
            yield return Click("Settings");
            yield return Screenshot("6-settings");
            yield return Screenshot("6-settings-wide", 960, 540);
            yield return Click("Close");
            yield return Click("MirrorBloom");
            yield return Screenshot("7-player");
            for (var n = 1; n <= 7; n++)
            {
                App.Open(Catalog.Find("Classic" + n));
                yield return new WaitForSecondsRealtime(1.5f);
                yield return Screenshot("8-classic" + n, 270, 480);
            }
        }

        /// <summary>
        /// Makes the App Review screenshot for every product: the screen it is
        /// bought on, at the size of a 6.7-inch iPhone held sideways.
        /// </summary>
        [UnityTest]
        public IEnumerator StoreReviewScreenshots()
        {
            yield return PassFirstRun();
            for (var i = 0; i < 60; i++) yield return null; // menu tiles are drawn a few per frame
            Ads.SetBannerWanted(false); // the simulated banner is only an empty strip
            var wanted = Products.All.ToList();
            foreach (var season in Catalog.Seasons)
            {
                yield return StoreScreenshot(season.PassId, wanted);
                yield return StoreScreenshot(season.UltimateId, wanted);
                foreach (var pack in season.Packs)
                {
                    App.Open(pack.Illusions.First(i => i != App.Entitlements.DailyIllusion));
                    yield return null;
                    Assert.That(Find("Buy pack"), Is.Not.Null, pack.Id);
                    yield return StoreScreenshot(pack.ProductId, wanted);
                    yield return Click("Close");
                }
            }
            yield return Click("Settings");
            yield return StoreScreenshot(Products.RemoveAds, wanted);
            Assert.That(wanted, Is.Empty, "Every product needs a screenshot");
        }

        static IEnumerator StoreScreenshot(string productId, System.Collections.Generic.List<string> wanted)
        {
            wanted.Remove(productId);
            var name = productId.Substring(productId.IndexOf("illusions.", StringComparison.Ordinal) + "illusions.".Length);
            yield return Screenshot(name, 2796, 1290, "store", 92);
        }

        /// <summary>Draws the interface through a camera, because batch mode has no screen to capture.</summary>
        static IEnumerator Screenshot(string name, int width = 540, int height = 960, string folder = "shots", int quality = 60)
        {
            if (SystemInfo.graphicsDeviceType == UnityEngine.Rendering.GraphicsDeviceType.Null) yield break;
            var canvas = App.GetComponentInChildren<Canvas>();
            var target = new RenderTexture(width, height, 24);
            var camera = Camera.main != null ? Camera.main : new GameObject("Shot").AddComponent<Camera>();
            camera.targetTexture = target;
            canvas.renderMode = RenderMode.ScreenSpaceCamera;
            canvas.worldCamera = camera;
            canvas.planeDistance = camera.nearClipPlane + 0.1f;
            for (var i = 0; i < 4; i++) yield return null;
            camera.Render();

            var previous = RenderTexture.active;
            RenderTexture.active = target;
            var picture = new Texture2D(width, height, TextureFormat.RGB24, false);
            picture.ReadPixels(new Rect(0, 0, width, height), 0, 0);
            RenderTexture.active = previous;
            Directory.CreateDirectory("test-results/" + folder);
            File.WriteAllBytes($"test-results/{folder}/{name}.jpg", picture.EncodeToJPG(quality));

            camera.targetTexture = null;
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            UnityEngine.Object.Destroy(target);
            UnityEngine.Object.Destroy(picture);
            yield return null;
        }
    }
}
