using System;
using System.Collections.Generic;
using System.Linq;

namespace KI
{
    /// <summary>
    /// Decides what the player may open. Purchases come from the store; ad
    /// unlocks and the daily free illusion are time-based.
    /// </summary>
    public sealed class Entitlements
    {
        public static readonly TimeSpan RentalLength = TimeSpan.FromMinutes(30);

        readonly SaveData data;
        readonly Func<DateTime> utcNow;

        public event Action Changed;

        public Entitlements(SaveData data, Func<DateTime> utcNow)
        {
            this.data = data;
            this.utcNow = utcNow;
        }

        public bool Owns(string productId) => productId != null && data.owned.Contains(productId);

        public bool AdsRemoved => Owns(Products.RemoveAds) || Catalog.Seasons.Any(s => Owns(s.UltimateId));

        public bool OwnsPack(Pack pack) => pack.IsFree || HasPass(pack.Season) || Owns(pack.ProductId);

        /// <summary>True with the pass, and also for someone who bought every pack one by one.</summary>
        public bool OwnsSeason(Season season) => season.Packs.All(OwnsPack);

        public bool OwnsEverySeason => Catalog.Seasons.All(OwnsSeason);

        bool HasPass(Season season) => Owns(season.PassId) || Owns(season.UltimateId);

        public bool CanOpen(Pack pack) => OwnsPack(pack) || RentalRemaining(pack) > TimeSpan.Zero;

        public bool CanOpen(Illusion illusion) => CanOpen(illusion.Pack) || illusion == DailyIllusion;

        /// <summary>One paid illusion is free each day; the same one for everyone.</summary>
        public Illusion DailyIllusion
        {
            get
            {
                var paid = Catalog.Packs.Where(p => !p.IsFree).ToList();
                // Step through the packs so consecutive days show different themes.
                var day = (int)(utcNow().Date - new DateTime(2026, 1, 1)).TotalDays;
                if (day < 0) day = 0;
                var pack = paid[day % paid.Count];
                return pack.Illusions[day / paid.Count % pack.Illusions.Count];
            }
        }

        /// <summary>Unlocks a pack after a completed rewarded ad.</summary>
        public void StartRental(Pack pack)
        {
            data.rentals.RemoveAll(r => r.pack == pack.Id);
            data.rentals.Add(new SaveData.Rental { pack = pack.Id, untilTicks = (utcNow() + RentalLength).Ticks });
            Changed?.Invoke();
        }

        public TimeSpan RentalRemaining(Pack pack)
        {
            var rental = data.rentals.Find(r => r.pack == pack.Id);
            if (rental == null) return TimeSpan.Zero;
            var remaining = new TimeSpan(rental.untilTicks - utcNow().Ticks);
            // More time left than a rental ever grants means the clock was turned back.
            return remaining > TimeSpan.Zero && remaining <= RentalLength ? remaining : TimeSpan.Zero;
        }

        /// <summary>Safe to call repeatedly: stores re-deliver unconfirmed purchases.</summary>
        public bool Grant(string productId)
        {
            if (!Products.IsKnown(productId)) return false;
            if (!data.owned.Contains(productId))
            {
                data.owned.Add(productId);
                Changed?.Invoke();
            }
            return true;
        }

        public void Revoke(string productId)
        {
            if (data.owned.Remove(productId)) Changed?.Invoke();
        }

        /// <summary>
        /// Makes local ownership match a successful store response, which is what
        /// removes refunded purchases. Never call this after a failed fetch.
        /// </summary>
        public void Reconcile(IEnumerable<string> ownedInStore)
        {
            var store = ownedInStore.Where(Products.IsKnown).Distinct().ToList();
            if (store.Count == data.owned.Count && store.All(data.owned.Contains)) return;
            data.owned.Clear();
            data.owned.AddRange(store);
            Changed?.Invoke();
        }
    }
}
