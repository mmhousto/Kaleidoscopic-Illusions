using System.Collections.Generic;
using System.Linq;
using TMPro;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.UI;

namespace KI
{
    /// <summary>Shows one illusion full screen. Tap to show or hide the controls.</summary>
    sealed class PlayerScreen : MonoBehaviour, IPointerClickHandler
    {
        const float AutoplaySeconds = 30;
        const float HideControlsAfter = 5;

        App app;
        RawImage picture;
        IllusionView view;
        GameObject controls;
        TextMeshProUGUI title;
        TextMeshProUGUI tip;
        Button autoplayButton;
        float shownFor;
        float controlsFor;

        public Illusion Current { get; private set; }
        public bool Autoplay { get; private set; }

        public static PlayerScreen Create(App app, Transform parent)
        {
            var root = Ui.Rect("Player", parent).Stretch();
            // Invisible, but receives taps even when a classic scene is showing behind it.
            root.gameObject.AddComponent<Image>().color = Color.clear;
            var screen = root.gameObject.AddComponent<PlayerScreen>();
            screen.app = app;
            screen.Build(root);
            return screen;
        }

        void Build(RectTransform root)
        {
            var pictureRect = Ui.Rect("Illusion", root).Stretch();
            picture = pictureRect.gameObject.AddComponent<RawImage>();
            picture.raycastTarget = false;
            view = pictureRect.gameObject.AddComponent<IllusionView>();

            var safe = Ui.Rect("Controls", root).Stretch();
            safe.gameObject.AddComponent<SafeArea>();
            controls = safe.gameObject;

            var top = Ui.Panel("Caption", safe, new Color(0.04f, 0.03f, 0.09f, 0.85f));
            top.anchorMin = new Vector2(0, 1);
            top.anchorMax = Vector2.one;
            top.pivot = new Vector2(0.5f, 1);
            top.offsetMin = new Vector2(30, 0);
            top.offsetMax = new Vector2(-30, -30);
            top.Column(8, 28);
            top.gameObject.AddComponent<ContentSizeFitter>().verticalFit = ContentSizeFitter.FitMode.PreferredSize;
            title = Ui.Label("", top, 46, Ui.Text, TextAlignmentOptions.Center, true);
            tip = Ui.Label("", top, 34, Ui.Dim, TextAlignmentOptions.Center);

            var bar = Ui.Row("Buttons", safe);
            bar.anchorMin = Vector2.zero;
            bar.anchorMax = new Vector2(1, 0);
            bar.pivot = new Vector2(0.5f, 0);
            bar.offsetMin = new Vector2(30, 30);
            bar.offsetMax = new Vector2(-30, 140);
            Ui.TextButton("Menu", "Menu", bar, Ui.Button, app.OpenMenu);
            Ui.TextButton("Previous", "Previous", bar, Ui.Button, () => app.Step(-1));
            autoplayButton = Ui.TextButton("Autoplay", "", bar, Ui.Button, () => SetAutoplay(!Autoplay));
            Ui.TextButton("Next", "Next", bar, Ui.Button, () => app.Step(1));
            SetAutoplay(false);
        }

        public void Show(Illusion illusion)
        {
            Current = illusion;
            shownFor = 0;
            title.text = illusion.Title;
            tip.text = illusion.Tip;
            ShowControls(true);
            picture.enabled = illusion.Scene == null;
            if (illusion.Scene == null) view.Show(illusion);
            else view.Clear();
        }

        public void Stop()
        {
            view.Clear();
            Current = null;
            SetAutoplay(false);
        }

        public void SetAutoplay(bool on)
        {
            Autoplay = on;
            autoplayButton.SetText(on ? "Auto: on" : "Auto: off");
            shownFor = 0;
        }

        /// <summary>The next illusion the player may open, wrapping around.</summary>
        public static Illusion Neighbour(Illusion from, int step, Entitlements entitlements)
        {
            List<Illusion> open = Catalog.AllIllusions.Where(i => i == from || entitlements.CanOpen(i)).ToList();
            var index = open.IndexOf(from) + step;
            return open[(index % open.Count + open.Count) % open.Count];
        }

        public void OnPointerClick(PointerEventData _) => ShowControls(!controls.activeSelf);

        void ShowControls(bool show)
        {
            controls.SetActive(show);
            controlsFor = 0;
        }

        void Update()
        {
            controlsFor += Time.unscaledDeltaTime;
            if (controls.activeSelf && controlsFor > HideControlsAfter) ShowControls(false);
            if (!Autoplay) return;
            shownFor += Time.unscaledDeltaTime;
            if (shownFor < AutoplaySeconds) return;
            shownFor = 0;
            app.Step(1);
        }
    }

    /// <summary>Keeps its rect clear of notches and system bars.</summary>
    sealed class SafeArea : MonoBehaviour
    {
        Rect applied;

        void Update()
        {
            var safe = Screen.safeArea;
            if (safe == applied || Screen.width == 0 || Screen.height == 0) return;
            applied = safe;
            var rect = (RectTransform)transform;
            rect.anchorMin = new Vector2(safe.xMin / Screen.width, safe.yMin / Screen.height);
            rect.anchorMax = new Vector2(safe.xMax / Screen.width, safe.yMax / Screen.height);
        }
    }
}
