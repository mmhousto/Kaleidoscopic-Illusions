using NUnit.Framework;
using UnityEngine;

namespace KI.Tests
{
    public sealed class SaveFileTests
    {
        string data, signature;

        [SetUp]
        public void SetUp()
        {
            data = PlayerPrefs.GetString("ki.save", "");
            signature = PlayerPrefs.GetString("ki.save.sig", "");
            PlayerPrefs.DeleteKey("ki.save");
            PlayerPrefs.DeleteKey("ki.save.sig");
        }

        [TearDown]
        public void PutBackTheDevelopersOwnSave()
        {
            PlayerPrefs.SetString("ki.save", data);
            PlayerPrefs.SetString("ki.save.sig", signature);
            PlayerPrefs.Save();
        }

        static void SaveSample(string device)
        {
            var save = new SaveData { gentleMotion = true, warningAccepted = true, adConsent = AdConsent.Limited };
            save.owned.Add(Catalog.Seasons[0].UltimateId);
            save.rentals.Add(new SaveData.Rental { pack = "neon", untilTicks = 5 });
            new SaveFile(device).Save(save);
        }

        [Test]
        public void RoundTrips()
        {
            SaveSample("device-a");
            var loaded = new SaveFile("device-a").Load();
            Assert.That(loaded.owned, Is.EqualTo(new[] { Catalog.Seasons[0].UltimateId }));
            Assert.That(loaded.rentals[0].untilTicks, Is.EqualTo(5));
            Assert.That(loaded.gentleMotion);
            Assert.That(loaded.adConsent, Is.EqualTo(AdConsent.Limited));
        }

        [Test]
        public void FirstRunIsEmpty() => Assert.That(new SaveFile("device-a").Load().owned, Is.Empty);

        [Test]
        public void EditedSaveLosesPurchasesButKeepsSafetySettings()
        {
            SaveSample("device-a");
            PlayerPrefs.SetString("ki.save", PlayerPrefs.GetString("ki.save").Replace(".ultimate", ""));
            var loaded = new SaveFile("device-a").Load();
            Assert.That(loaded.owned, Is.Empty);
            Assert.That(loaded.rentals, Is.Empty);
            Assert.That(loaded.gentleMotion);
        }

        [Test]
        public void SaveCopiedFromAnotherDeviceLosesPurchases()
        {
            SaveSample("device-a");
            Assert.That(new SaveFile("device-b").Load().owned, Is.Empty);
        }

        [Test]
        public void CorruptSaveStartsFresh()
        {
            PlayerPrefs.SetString("ki.save", "{not json");
            Assert.That(new SaveFile("device-a").Load().owned, Is.Empty);
        }
    }
}
