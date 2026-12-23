using System;
using System.Linq;
using NUnit.Framework;

namespace KI.Tests
{
    public sealed class EntitlementTests
    {
        DateTime now;
        SaveData data;
        Entitlements owned;

        static Pack Paid(int index) => Catalog.Packs.Where(p => !p.IsFree).ElementAt(index);
        static Pack Free => Catalog.Packs.First(p => p.IsFree);

        [SetUp]
        public void SetUp()
        {
            now = new DateTime(2026, 6, 1, 12, 0, 0, DateTimeKind.Utc);
            data = new SaveData();
            owned = new Entitlements(data, () => now);
        }

        [Test]
        public void NewPlayerOnlyHasFreePacks()
        {
            Assert.That(owned.CanOpen(Free));
            Assert.That(Catalog.Packs.Where(p => !p.IsFree).Any(owned.CanOpen), Is.False);
            Assert.That(owned.AdsRemoved, Is.False);
        }

        [Test]
        public void PackPurchaseUnlocksOnlyThatPack()
        {
            Assert.That(owned.Grant(Paid(0).ProductId));
            Assert.That(owned.CanOpen(Paid(0)));
            Assert.That(owned.CanOpen(Paid(1)), Is.False);
            Assert.That(owned.AdsRemoved, Is.False);
        }

        [Test]
        public void BundlesGrantWhatTheyPromise()
        {
            owned.Grant(Products.AllPacks);
            Assert.That(owned.OwnsEveryPack);
            Assert.That(owned.AdsRemoved, Is.False);

            data.owned.Clear();
            owned.Grant(Products.RemoveAds);
            Assert.That(owned.OwnsEveryPack, Is.False);
            Assert.That(owned.AdsRemoved);

            data.owned.Clear();
            owned.Grant(Products.Ultimate);
            Assert.That(owned.OwnsEveryPack);
            Assert.That(owned.AdsRemoved);
            Assert.That(Catalog.Packs.All(owned.CanOpen));
        }

        [Test]
        public void RepeatedAndUnknownGrantsAreHarmless()
        {
            var changes = 0;
            owned.Changed += () => changes++;
            owned.Grant(Products.RemoveAds);
            owned.Grant(Products.RemoveAds);
            Assert.That(owned.Grant("com.example.unknown"), Is.False);
            Assert.That(data.owned, Has.Count.EqualTo(1));
            Assert.That(changes, Is.EqualTo(1));
        }

        [Test]
        public void ReconcileRemovesRefundsAndAddsRestores()
        {
            owned.Grant(Paid(0).ProductId);
            owned.Reconcile(new[] { Paid(1).ProductId, "com.example.unknown" });
            Assert.That(owned.CanOpen(Paid(0)), Is.False);
            Assert.That(owned.CanOpen(Paid(1)));
            Assert.That(data.owned, Has.Count.EqualTo(1));
        }

        [Test]
        public void ReconcileKeepsAnAdUnlock()
        {
            owned.StartRental(Paid(2));
            owned.Reconcile(new string[0]);
            Assert.That(owned.CanOpen(Paid(2)));
        }

        [Test]
        public void AdUnlockLastsHalfAnHour()
        {
            owned.StartRental(Paid(0));
            now = now.AddMinutes(29);
            Assert.That(owned.CanOpen(Paid(0)));
            Assert.That(owned.CanOpen(Paid(1)), Is.False);
            now = now.AddMinutes(1);
            Assert.That(owned.CanOpen(Paid(0)), Is.False);
        }

        [Test]
        public void SecondAdRestartsTheTimerInsteadOfStacking()
        {
            owned.StartRental(Paid(0));
            now = now.AddMinutes(20);
            owned.StartRental(Paid(0));
            Assert.That(owned.RentalRemaining(Paid(0)), Is.EqualTo(Entitlements.RentalLength));
            Assert.That(data.rentals, Has.Count.EqualTo(1));
        }

        [Test]
        public void TurningTheClockBackEndsAnAdUnlock()
        {
            owned.StartRental(Paid(0));
            now = now.AddHours(-3);
            Assert.That(owned.CanOpen(Paid(0)), Is.False);
        }

        [Test]
        public void DailyIllusionIsPaidContentThatChangesEachDay()
        {
            var first = owned.DailyIllusion;
            Assert.That(first.Pack.IsFree, Is.False);
            Assert.That(owned.CanOpen(first));
            Assert.That(owned.CanOpen(first.Pack), Is.False);
            now = now.AddDays(1);
            Assert.That(owned.DailyIllusion, Is.Not.EqualTo(first));
            Assert.That(owned.CanOpen(first), Is.False);
        }

        [Test]
        public void DailyIllusionEventuallyShowsEverything()
        {
            var paid = Catalog.AllIllusions.Where(i => !i.Pack.IsFree).ToList();
            var seen = Enumerable.Range(0, paid.Count).Select(_ => { now = now.AddDays(1); return owned.DailyIllusion; }).Distinct();
            Assert.That(seen.Count(), Is.EqualTo(paid.Count));
        }

        [Test]
        public void DailyIllusionSurvivesAWrongClock()
        {
            now = new DateTime(1999, 1, 1);
            Assert.That(owned.DailyIllusion, Is.Not.Null);
        }
    }

    public sealed class AdPacingTests
    {
        static AdPacing After(int illusions)
        {
            var pacing = new AdPacing();
            for (var i = 0; i < illusions; i++) pacing.IllusionViewed();
            return pacing;
        }

        [Test]
        public void NoAdAtTheStart() => Assert.That(After(10).CanInterrupt(AdPacing.FirstAdAfter - 1, false), Is.False);

        [Test]
        public void NoAdUntilEnoughIllusions()
        {
            Assert.That(After(AdPacing.IllusionsBetweenAds - 1).CanInterrupt(999, false), Is.False);
            Assert.That(After(AdPacing.IllusionsBetweenAds).CanInterrupt(999, false));
        }

        [Test]
        public void NeverAnAdOnceAdsAreRemoved() => Assert.That(After(50).CanInterrupt(9999, true), Is.False);

        [Test]
        public void AdsAreSpacedOut()
        {
            var pacing = After(5);
            pacing.AdShown(200);
            for (var i = 0; i < 5; i++) pacing.IllusionViewed();
            Assert.That(pacing.CanInterrupt(200 + AdPacing.SecondsBetweenAds - 1, false), Is.False);
            Assert.That(pacing.CanInterrupt(200 + AdPacing.SecondsBetweenAds, false));
        }
    }
}
