#if (UNITY_IOS || UNITY_ANDROID) && !UNITY_EDITOR
using System;
using System.Collections.Generic;
using System.Linq;
using UnityEngine;
using UnityEngine.Purchasing;
using UnityEngine.Purchasing.Security;

namespace KI
{
    /// <summary>App Store and Google Play purchases through Unity IAP 5.</summary>
    public sealed class MobileStore : IStore
    {
        readonly Entitlements entitlements;
        readonly Action save;
        readonly StoreController store;
        readonly CrossPlatformValidator googleValidator;

        public bool Ready { get; private set; }
        public event Action ReadyChanged;
        public event Action<string, PurchaseResult> PurchaseFinished;

        public MobileStore(Entitlements entitlements, Action save, string googlePublicKey)
        {
            this.entitlements = entitlements;
            this.save = save;

#if UNITY_ANDROID
            if (string.IsNullOrWhiteSpace(googlePublicKey))
                Debug.LogWarning("MonetizationConfig has no Google Play public key: receipts are not verified.");
            else
                googleValidator = new CrossPlatformValidator(Convert.FromBase64String(googlePublicKey.Trim()), Application.identifier);
#endif

            // Subscribe before connecting: unfinished purchases can arrive immediately.
            store = UnityIAPServices.StoreController();
            store.OnStoreConnected += OnConnected;
            store.OnStoreDisconnected += failure => SetReady(false, failure.Message);
            store.OnProductsFetched += OnProductsFetched;
            store.OnProductsFetchFailed += failure => SetReady(Ready, failure.FailureReason);
            store.OnPurchasesFetched += OnPurchasesFetched;
            store.OnPurchasesFetchFailed += failure => Debug.LogWarning("Could not fetch purchases: " + failure.Message);
            store.OnPurchasePending += OnPending;
            store.OnPurchaseConfirmed += OnConfirmed;
            store.OnPurchaseFailed += OnFailed;
            store.OnPurchaseDeferred += order => Finish(order, PurchaseResult.Pending);
            if (store.AppleStoreExtendedPurchaseService != null)
                store.AppleStoreExtendedPurchaseService.OnEntitlementRevoked += OnRevoked;
        }

        public async void Connect()
        {
            try { await store.Connect(); }
            catch (Exception e) { SetReady(false, e.Message); }
        }

        public string PriceOf(string productId)
        {
            var product = store.GetProducts().FirstOrDefault(p => p.definition.id == productId);
            return product != null && product.availableToPurchase ? product.metadata.localizedPriceString : null;
        }

        public void Buy(string productId)
        {
            if (Ready) store.PurchaseProduct(productId);
            else PurchaseFinished?.Invoke(productId, PurchaseResult.Failed);
        }

        public void Restore(Action<bool> done)
        {
            if (!Ready) { done(false); return; }
            store.RestoreTransactions((ok, error) =>
            {
                if (!ok) Debug.LogWarning("Restore failed: " + error);
                else store.FetchPurchases();
                done(ok);
            });
        }

        void OnConnected() => store.FetchProducts(
            Products.All.Select(id => new ProductDefinition(id, ProductType.NonConsumable)).ToList());

        void OnProductsFetched(List<Product> products)
        {
            SetReady(products.Count > 0, null);
            store.FetchPurchases();
        }

        void OnPurchasesFetched(Orders orders)
        {
            // Pending orders are still paid for; they are delivered through OnPending.
            var owned = orders.ConfirmedOrders.Cast<Order>().Concat(orders.PendingOrders)
                .Where(IsGenuine).SelectMany(ProductIds);
            entitlements.Reconcile(owned);
            save();
        }

        void OnPending(PendingOrder order)
        {
            if (!IsGenuine(order))
            {
                Finish(order, PurchaseResult.Failed);
                return;
            }
            // Grant and save first. If the app dies before confirming, the store delivers again.
            foreach (var id in ProductIds(order)) entitlements.Grant(id);
            save();
            store.ConfirmPurchase(order);
        }

        void OnConfirmed(Order order)
        {
            // A failed confirmation is retried by the store; the content is already granted.
            if (order is FailedOrder failed) Debug.LogWarning("Confirmation failed: " + failed.FailureReason);
            Finish(order, PurchaseResult.Success);
        }

        void OnFailed(FailedOrder order)
        {
            var cancelled = order.FailureReason == PurchaseFailureReason.UserCancelled;
            if (!cancelled) Debug.LogWarning("Purchase failed: " + order.FailureReason);
            Finish(order, cancelled ? PurchaseResult.Cancelled : PurchaseResult.Failed);
        }

        void OnRevoked(string productId)
        {
            entitlements.Revoke(productId);
            save();
        }

        // Apple verifies StoreKit 2 transactions on the device; Google receipts need our check.
        bool IsGenuine(Order order)
        {
            if (googleValidator == null) return true;
            try
            {
                var receipts = googleValidator.Validate(order.Info.Receipt);
                return ProductIds(order).All(id => receipts.Any(r => r.productID == id));
            }
            catch (IAPSecurityException)
            {
                Debug.LogWarning("Rejected a purchase with an invalid receipt.");
                return false;
            }
        }

        static IEnumerable<string> ProductIds(Order order) =>
            order.CartOrdered.Items().Where(i => i.Product != null).Select(i => i.Product.definition.id);

        void Finish(Order order, PurchaseResult result)
        {
            foreach (var id in ProductIds(order).ToList()) PurchaseFinished?.Invoke(id, result);
        }

        void SetReady(bool ready, string problem)
        {
            if (!string.IsNullOrEmpty(problem)) Debug.LogWarning("Store: " + problem);
            Ready = ready;
            ReadyChanged?.Invoke();
        }
    }
}
#endif
