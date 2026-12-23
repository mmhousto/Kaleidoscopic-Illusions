using System;
using System.Linq;

namespace KI
{
    public enum PurchaseResult { Success, Cancelled, Pending, Failed }

    public interface IStore
    {
        /// <summary>True once prices are known and purchases can start.</summary>
        bool Ready { get; }
        event Action ReadyChanged;
        /// <summary>Raised when a purchase finishes, with the product ID.</summary>
        event Action<string, PurchaseResult> PurchaseFinished;

        void Connect();
        /// <summary>Localised price, or null when the product is unavailable.</summary>
        string PriceOf(string productId);
        void Buy(string productId);
        void Restore(Action<bool> done);
    }

    /// <summary>Used where there is no app store, such as WebGL.</summary>
    public sealed class NoStore : IStore
    {
        public bool Ready => false;
        public event Action ReadyChanged { add { } remove { } }
        public event Action<string, PurchaseResult> PurchaseFinished { add { } remove { } }
        public void Connect() { }
        public string PriceOf(string productId) => null;
        public void Buy(string productId) { }
        public void Restore(Action<bool> done) => done(false);
    }

#if UNITY_EDITOR
    /// <summary>Editor-only store. It is compiled out of every player build.</summary>
    public sealed class SimulatedStore : IStore
    {
        readonly Entitlements entitlements;

        public PurchaseResult NextResult = PurchaseResult.Success;

        public SimulatedStore(Entitlements entitlements) => this.entitlements = entitlements;

        public bool Ready { get; private set; }
        public event Action ReadyChanged;
        public event Action<string, PurchaseResult> PurchaseFinished;

        public void Connect()
        {
            Ready = true;
            ReadyChanged?.Invoke();
        }

        public string PriceOf(string productId)
        {
            if (!Ready || !Products.IsKnown(productId)) return null;
            if (Catalog.Seasons.Any(s => s.PassId == productId)) return "$9.99";
            if (Catalog.Seasons.Any(s => s.UltimateId == productId)) return "$11.99";
            return productId == Products.RemoveAds ? "$2.99" : "$1.99";
        }

        public void Buy(string productId)
        {
            if (NextResult == PurchaseResult.Success) entitlements.Grant(productId);
            PurchaseFinished?.Invoke(productId, NextResult);
        }

        public void Restore(Action<bool> done) => done(true);
    }
#endif
}
