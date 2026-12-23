using System;
using System.Linq;
using TMPro;
using UnityEngine;
using UnityEngine.UI;

namespace KI
{
    /// <summary>Scales a dialog down when it is taller than the screen, as Settings is in landscape.</summary>
    sealed class ShrinkToFit : MonoBehaviour
    {
        const float MostOfScreen = 0.94f;

        void LateUpdate()
        {
            var card = (RectTransform)transform;
            var room = ((RectTransform)card.parent).rect.height * MostOfScreen;
            if (card.rect.height > 0) card.localScale = Vector3.one * Mathf.Min(1f, room / card.rect.height);
        }
    }

    /// <summary>Dialogs that sit on top of the current screen.</summary>
    sealed class Sheets
    {
        readonly App app;
        readonly Transform parent;
        GameObject current;
        Action refresh;

        public Sheets(App app, Transform parent)
        {
            this.app = app;
            this.parent = parent;
        }

        public bool IsOpen => current != null;
        /// <summary>False for the first-run questions, which need an answer.</summary>
        public bool CanDismiss { get; private set; }

        public void Close()
        {
            if (current != null) UnityEngine.Object.Destroy(current);
            current = null;
            refresh = null;
        }

        public void Refresh() => refresh?.Invoke();

        RectTransform Open(string name, string title, bool canDismiss)
        {
            Close();
            CanDismiss = canDismiss;
            var shade = Ui.Panel(name, parent, new Color(0.02f, 0.01f, 0.05f, 0.88f), false).Stretch();
            current = shade.gameObject;
            var card = Ui.Panel("Card", shade, Ui.Card);
            card.anchorMin = card.anchorMax = card.pivot = new Vector2(0.5f, 0.5f);
            card.sizeDelta = new Vector2(940, 0);
            card.Column(26, 48);
            card.gameObject.AddComponent<ShrinkToFit>();
            card.gameObject.AddComponent<ContentSizeFitter>().verticalFit = ContentSizeFitter.FitMode.PreferredSize;
            Ui.Label(title, card, 50, Ui.Text, TextAlignmentOptions.Center, true);
            return card;
        }

        static void Body(string text, Transform card) => Ui.Label(text, card, 36, Ui.Dim, TextAlignmentOptions.Center);

        public void ShowWarning(Action<bool> accepted)
        {
            var card = Open("Safety warning", "Before you start", false);
            Body("This app shows moving, high-contrast patterns. They may trigger seizures in people with photosensitive epilepsy.\n\n"
                 + "Stop straight away if you feel dizzy, sick or unwell. Do not use it while driving or walking.", card);
            Ui.TextButton("Accept", "I understand", card, Ui.Accent, () => accepted(false));
            Ui.TextButton("Accept gentle", "I understand, use gentle motion", card, Ui.Button, () => accepted(true));
        }

        public void ShowAdChoice(bool canDismiss, Action<AdConsent> chosen)
        {
            var card = Open("Ad choice", "Choose your ads", canDismiss);
            Body("Ads pay for the free illusions. With your permission, our ad partners use data from this device to show ads that fit you.\n\n"
                 + "If you say no, you still see ads and nothing else changes. You can switch at any time in Settings.", card);
            // Both answers look the same on purpose: this has to be a free choice.
            Ui.TextButton("Ads personalized", "Yes, personalize my ads", card, Ui.Button, () => chosen(AdConsent.Personalized));
            Ui.TextButton("Ads limited", "No, don't personalize", card, Ui.Button, () => chosen(AdConsent.Limited));
            PrivacyLink(card);
        }

        public void ShowOffer(Pack pack, Illusion preview)
        {
            var card = Open("Offer", pack.Title, true);
            var holder = Ui.Rect("Live preview", card);
            holder.gameObject.AddComponent<LayoutElement>().preferredHeight = app.IsLandscape ? 300 : 620;
            holder.gameObject.AddComponent<RawImage>();
            LayoutRebuilder.ForceRebuildLayoutImmediate(card);
            holder.gameObject.AddComponent<IllusionView>().Show(preview);
            Body($"{preview.Title} is one of {pack.Illusions.Count} illusions in this pack.", card);

            var buy = Ui.TextButton("Buy pack", "", card, Ui.Accent, () => app.Buy(pack.ProductId));
            var watch = Ui.TextButton("Watch ad", "", card, Ui.Button, () => app.WatchAdFor(pack));
            var pass = Ui.TextButton("Buy pass", "", card, Ui.Button, () => app.Buy(pack.Season.PassId));
            Ui.TextButton("Close", "Not now", card, Ui.Button, Close);
            refresh = () =>
            {
                if (app.Entitlements.CanOpen(preview))
                {
                    Close();
                    app.Open(preview);
                    return;
                }
                app.ShowPrice(buy, "Unlock this pack", pack.ProductId);
                app.ShowPrice(pass, $"{pack.Season.Title} Pass: all {pack.Season.Packs.Count} packs", pack.Season.PassId);
                app.ShowWatchAd(watch, pack);
            };
            Refresh();
        }

        public void ShowSettings()
        {
            var card = Open("Settings", "Settings", true);
            var gentle = Ui.TextButton("Gentle motion", "", card, Ui.Button, () => app.SetGentleMotion(!app.Save.gentleMotion));
            var removeAds = Ui.TextButton("Remove ads", "", card, Ui.Accent, () => app.Buy(Products.RemoveAds));
            var passes = Catalog.Seasons.ToDictionary(s => s, s =>
                Ui.TextButton("Buy pass " + s.Number, "", card, Ui.Button, () => app.Buy(s.PassId)));
            Ui.TextButton("Restore", "Restore purchases", card, Ui.Button, app.RestorePurchases);
            if (app.AdsEnabled && !app.Config.childDirected)
                Ui.TextButton("Ad choices", "Ad privacy choices", card, Ui.Button, app.ChangeAdChoice);
            PrivacyLink(card);
            Body("Removing ads stops banners and ads between illusions. You can still choose to watch one to try a pack.", card);
            Ui.TextButton("Close", "Done", card, Ui.Button, Close);
            Ui.Label("Version " + Application.version, card, 28, Ui.Dim, TextAlignmentOptions.Center);
            refresh = () =>
            {
                gentle.SetText(app.Save.gentleMotion ? "Gentle motion: on" : "Gentle motion: off");
                app.ShowPrice(removeAds, "Remove ads", Products.RemoveAds);
                removeAds.gameObject.SetActive(!app.Entitlements.AdsRemoved);
                foreach (var (season, pass) in passes)
                {
                    app.ShowPrice(pass, season.Title + " Pass", season.PassId);
                    pass.gameObject.SetActive(!app.Entitlements.OwnsSeason(season));
                }
            };
            Refresh();
        }

        void PrivacyLink(Transform card)
        {
            var url = app.Config.privacyPolicyUrl;
            if (url.StartsWith("https://", StringComparison.Ordinal))
                Ui.TextButton("Privacy policy", "Privacy policy", card, Ui.Button, () => Application.OpenURL(url));
        }
    }
}
