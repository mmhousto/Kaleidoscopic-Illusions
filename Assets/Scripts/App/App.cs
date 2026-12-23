using System;
using System.Collections;
using TMPro;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace KI
{
    /// <summary>
    /// Entry point, placed in the MainMenu scene. Owns the interface, the store
    /// and the ads, and survives the scene changes made by the classic illusions.
    /// </summary>
    public sealed class App : MonoBehaviour
    {
        const string MenuScene = "MainMenu";
        const float GentleSpeed = 0.4f;

        public static App Instance { get; private set; }

        /// <summary>Tests replace this to move time forward.</summary>
        public static Func<DateTime> UtcNow = () => DateTime.UtcNow;

        /// <summary>Above zero, every frame counts as this long, however slowly it was drawn. For recording.</summary>
        public static float RecordingFrame;

        public static float FrameSeconds => RecordingFrame > 0 ? RecordingFrame : Time.unscaledDeltaTime;

        SaveFile file;
        AdPacing pacing;
        Canvas canvas;
        CanvasScaler scaler;
        SelectScreen menu;
        GameObject menuRoot;
        PlayerScreen player;
        Sheets sheets;
        GameObject toast;
        TextMeshProUGUI toastText;
        Coroutine toastTimer;
        float untilTick;
        bool adRunning;

        public SaveData Save { get; private set; }
        public Entitlements Entitlements { get; private set; }
        public IStore Store { get; private set; }
        public IAds Ads { get; private set; }
        public MonetizationConfig Config { get; private set; }

        public bool AdsEnabled => !(Ads is NoAds);
        public bool IsLandscape => canvas.pixelRect.width > canvas.pixelRect.height;
        public Illusion Playing => player.Current;

        void Awake()
        {
            if (Instance != null)
            {
                Destroy(gameObject);
                return;
            }
            Instance = this;
            DontDestroyOnLoad(gameObject);
            Application.targetFrameRate = 60;
            Screen.sleepTimeout = SleepTimeout.SystemSetting;

            Config = MonetizationConfig.Load();
            file = new SaveFile(SystemInfo.deviceUniqueIdentifier);
            Save = file.Load();
            Entitlements = new Entitlements(Save, () => UtcNow());
            pacing = new AdPacing();
            CreateServices();
            BuildInterface();
            ApplyMotion();

            Entitlements.Changed += OnEntitlementsChanged;
            Store.ReadyChanged += RefreshInterface;
            Store.PurchaseFinished += OnPurchaseFinished;
            Ads.RewardedReadyChanged += RefreshInterface;
            Ads.BannerVisibleChanged += menu.SetBannerVisible;
            SceneManager.sceneLoaded += OnSceneLoaded;

            OpenMenu();
            Store.Connect();
            FirstRunQuestions();
        }

        void CreateServices()
        {
#if UNITY_EDITOR
            Store = new SimulatedStore(Entitlements);
            Ads = new SimulatedAds();
#elif UNITY_IOS || UNITY_ANDROID
            Store = new MobileStore(Entitlements, SaveNow, Config.googlePlayPublicKey);
            Ads = Config.ForThisPlatform.appKey.Length > 0 ? (IAds)LevelPlayAds.Create(gameObject, Config) : new NoAds();
#else
            Store = new NoStore();
            Ads = new NoAds();
#endif
        }

        void BuildInterface()
        {
            var root = new GameObject("Interface", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            root.transform.SetParent(transform, false);
            canvas = root.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = 100;
            scaler = root.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            FitCanvas();

            var events = new GameObject("Events", typeof(EventSystem), typeof(StandaloneInputModule));
            events.transform.SetParent(transform, false);

            player = PlayerScreen.Create(this, root.transform);
            // Fills the area behind notches; the menu itself stays inside the safe area.
            var menuBack = Ui.Panel("Menu", root.transform, Ui.Background, false).Stretch();
            menuRoot = menuBack.gameObject;
            var menuSafe = Ui.Rect("Safe area", menuBack).Stretch();
            menuSafe.gameObject.AddComponent<SafeArea>();
            menu = SelectScreen.Create(this, menuSafe);
            var sheetArea = Ui.Rect("Sheets", root.transform).Stretch();
            sheets = new Sheets(this, sheetArea);

            var toastRect = Ui.Panel("Toast", root.transform, Ui.Button);
            toastRect.anchorMin = toastRect.anchorMax = toastRect.pivot = new Vector2(0.5f, 0);
            toastRect.anchoredPosition = new Vector2(0, 230);
            toastRect.sizeDelta = new Vector2(900, 120);
            toastRect.GetComponent<Image>().raycastTarget = false;
            toastText = Ui.Label("", toastRect, 34, Ui.Text, TextAlignmentOptions.Center);
            toastText.rectTransform.Stretch(24, 8, 24, 8);
            toast = toastRect.gameObject;
            toast.SetActive(false);
        }

        void FitCanvas()
        {
            // iPads and iPhone Duo are wider for their height, so they fit more on a row.
            var wide = canvas.pixelRect.width > canvas.pixelRect.height * 0.6f;
            scaler.referenceResolution = IsLandscape ? new Vector2(1920, 1080) : new Vector2(wide ? 1440 : 1080, 1920);
            scaler.matchWidthOrHeight = IsLandscape ? 1 : 0;
        }

        // First run --------------------------------------------------------

        void FirstRunQuestions()
        {
            if (!Save.warningAccepted)
            {
                sheets.ShowWarning(gentle =>
                {
                    Save.warningAccepted = true;
                    SetGentleMotion(gentle);
                    sheets.Close();
                    FirstRunQuestions();
                });
                return;
            }
            if (!AdsEnabled || (Entitlements.OwnsEverySeason && Entitlements.AdsRemoved)) return;
            if (Config.childDirected) Save.adConsent = AdConsent.Limited;
            if (Save.adConsent == AdConsent.NotAsked)
            {
                sheets.ShowAdChoice(false, choice =>
                {
                    SetAdConsent(choice);
                    sheets.Close();
                    StartAds();
                });
                return;
            }
            StartAds();
        }

        // No ad code runs until the player has answered both questions.
        void StartAds()
        {
            Ads.Begin(Save.adConsent);
            UpdateBanner();
        }

        void SetAdConsent(AdConsent choice)
        {
            Save.adConsent = choice;
            SaveNow();
        }

        public void ChangeAdChoice() => sheets.ShowAdChoice(true, choice =>
        {
            SetAdConsent(choice);
            Ads.SetConsent(choice);
            OpenSettings();
        });

        // Navigation -------------------------------------------------------

        public void Open(Illusion illusion)
        {
            if (!Entitlements.CanOpen(illusion))
            {
                sheets.ShowOffer(illusion.Pack, illusion);
                return;
            }
            BetweenIllusions(() => Play(illusion));
        }

        public void Step(int direction)
        {
            if (Playing != null) Open(PlayerScreen.Neighbour(Playing, direction, Entitlements));
        }

        void Play(Illusion illusion)
        {
            sheets.Close();
            var scene = illusion.Scene ?? MenuScene;
            if (SceneManager.GetActiveScene().name != scene) SceneManager.LoadScene(scene);
            menuRoot.SetActive(false);
            player.gameObject.SetActive(true);
            player.Show(illusion);
            ApplyMotion();
            pacing.IllusionViewed();
            Screen.sleepTimeout = SleepTimeout.NeverSleep;
            UpdateBanner();
        }

        public void OpenMenu()
        {
            if (Playing?.Scene != null) SceneManager.LoadScene(MenuScene);
            player.Stop();
            ApplyMotion();
            player.gameObject.SetActive(false);
            menuRoot.SetActive(true);
            menu.Refresh();
            Screen.sleepTimeout = SleepTimeout.SystemSetting;
            UpdateBanner();
        }

        public void OpenSettings() => sheets.ShowSettings();

        void OnSceneLoaded(Scene scene, LoadSceneMode mode)
        {
            // Some classic scenes bring their own event system; ours is already running.
            foreach (var other in FindObjectsByType<EventSystem>(FindObjectsInactive.Include))
                if (!other.transform.IsChildOf(transform)) Destroy(other.gameObject);
        }

        void Update()
        {
            FitCanvas();
            if (Input.GetKeyDown(KeyCode.Escape)) GoBack();

            untilTick -= Time.unscaledDeltaTime;
            if (untilTick > 0) return;
            untilTick = 1;
            if (Playing == null) menu.Refresh(); // counts ad unlocks down
        }

        public void GoBack()
        {
            if (sheets.IsOpen)
            {
                if (sheets.CanDismiss) sheets.Close();
            }
            else if (Playing != null) OpenMenu();
            else Application.Quit();
        }

        // Money ------------------------------------------------------------

        public void Buy(string productId)
        {
            if (Store.PriceOf(productId) == null) Toast("The store is not available right now.");
            else Store.Buy(productId);
        }

        public void RestorePurchases()
        {
            Toast("Checking your purchases...");
            Store.Restore(ok => Toast(ok ? "Your purchases are up to date." : "Could not reach the store. Please try again."));
        }

        void OnPurchaseFinished(string productId, PurchaseResult result)
        {
            if (result == PurchaseResult.Success) Toast("Thank you! It's unlocked.");
            else if (result == PurchaseResult.Pending) Toast("Waiting for approval. It unlocks once approved.");
            else if (result == PurchaseResult.Failed) Toast("The purchase did not go through.");
            RefreshInterface();
        }

        void OnEntitlementsChanged()
        {
            SaveNow();
            UpdateBanner();
            RefreshInterface();
        }

        public void WatchAdFor(Pack pack)
        {
            if (adRunning || !Ads.RewardedReady) return;
            adRunning = true;
            Ads.ShowRewarded(
                earned: () =>
                {
                    Entitlements.StartRental(pack);
                    Toast($"{pack.Title} is unlocked for {KI.Entitlements.RentalLength.TotalMinutes} minutes.");
                },
                closed: () =>
                {
                    adRunning = false;
                    pacing.AdShown(Time.realtimeSinceStartup);
                    RefreshInterface();
                });
        }

        void BetweenIllusions(Action then)
        {
            if (adRunning) return;
            if (!Ads.InterstitialReady || !pacing.CanInterrupt(Time.realtimeSinceStartup, Entitlements.AdsRemoved))
            {
                then();
                return;
            }
            adRunning = true;
            Ads.ShowInterstitial(() =>
            {
                adRunning = false;
                pacing.AdShown(Time.realtimeSinceStartup);
                then();
            });
        }

        void UpdateBanner() => Ads.SetBannerWanted(Playing == null && !Entitlements.AdsRemoved);

        // Labels shared by the menu and the sheets -------------------------

        public void ShowPrice(Button button, string action, string productId)
        {
            var price = Store.PriceOf(productId);
            button.interactable = price != null;
            button.SetText(price != null ? $"{action}  {price}" : action);
        }

        public void ShowWatchAd(Button button, Pack pack)
        {
            button.gameObject.SetActive(AdsEnabled && !Entitlements.CanOpen(pack));
            button.interactable = Ads.RewardedReady;
            button.SetText(Ads.RewardedReady ? $"Watch ad: {KI.Entitlements.RentalLength.TotalMinutes} min free" : "No ad right now");
        }

        // Housekeeping -----------------------------------------------------

        public void SetGentleMotion(bool on)
        {
            Save.gentleMotion = on;
            SaveNow();
            ApplyMotion();
            RefreshInterface();
        }

        // The classic scenes run on scaled time, the shader illusions on Speed.
        void ApplyMotion()
        {
            IllusionView.Speed = Save.gentleMotion ? GentleSpeed : 1f;
            Time.timeScale = IllusionView.Speed * (Playing?.SceneSpeed ?? 1f);
        }

        void SaveNow() => file.Save(Save);

        void RefreshInterface()
        {
            menu.Refresh();
            // An open offer reacts to a new unlock by starting the illusion, so wait for the ad to end.
            if (!adRunning) sheets.Refresh();
        }

        public void Toast(string message)
        {
            toastText.text = message;
            toast.SetActive(true);
            if (toastTimer != null) StopCoroutine(toastTimer);
            toastTimer = StartCoroutine(HideToast());
        }

        IEnumerator HideToast()
        {
            yield return new WaitForSecondsRealtime(3.5f);
            toast.SetActive(false);
        }

        void OnDestroy()
        {
            if (Instance != this) return;
            SceneManager.sceneLoaded -= OnSceneLoaded;
            Time.timeScale = 1f;
            Instance = null;
        }
    }
}
