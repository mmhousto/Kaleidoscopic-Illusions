#if (UNITY_IOS || UNITY_ANDROID) && !UNITY_EDITOR
using System;
using System.Collections;
using Unity.Services.LevelPlay;
using UnityEngine;
#if UNITY_IOS
using Unity.Advertisement.IosSupport;
#endif

namespace KI
{
    /// <summary>Rewarded, interstitial and banner ads through Unity LevelPlay.</summary>
    public sealed class LevelPlayAds : MonoBehaviour, IAds
    {
        const float FirstRetry = 15f;
        const float LongestRetry = 240f;
        // On iOS a banner load can be dropped without any callback, so it is tried again after this long.
        const float BannerTimeout = 90f;

        MonetizationConfig config;
        MonetizationConfig.AdKeys keys;
        LevelPlayRewardedAd rewarded;
        LevelPlayInterstitialAd interstitial;
        LevelPlayBannerAd banner;
        float rewardedRetry = FirstRetry;
        float interstitialRetry = FirstRetry;
        float bannerRetry = FirstRetry;
        bool started;
        bool initialised;
        bool bannerWanted;
        bool bannerLoaded;
        Action onEarned;
        Action onRewardedClosed;
        Action onInterstitialClosed;

        public bool RewardedReady => rewarded != null && rewarded.IsAdReady() && !LevelPlayRewardedAd.IsPlacementCapped(keys.placement);
        public bool InterstitialReady => interstitial != null && interstitial.IsAdReady() && !LevelPlayInterstitialAd.IsPlacementCapped(keys.placement);
        public event Action RewardedReadyChanged;
        public event Action<bool> BannerVisibleChanged;

        public static LevelPlayAds Create(GameObject host, MonetizationConfig config)
        {
            var ads = host.AddComponent<LevelPlayAds>();
            ads.config = config;
            ads.keys = config.ForThisPlatform;
            return ads;
        }

        public void Begin(AdConsent consent)
        {
            if (started) return;
            started = true;
            StartCoroutine(Initialise(consent));
        }

        IEnumerator Initialise(AdConsent consent)
        {
#if UNITY_IOS
            // Only ask Apple's tracking question if the player already said yes to personalized ads.
            if (consent == AdConsent.Personalized && !config.childDirected
                && ATTrackingStatusBinding.GetAuthorizationTrackingStatus() == ATTrackingStatusBinding.AuthorizationTrackingStatus.NOT_DETERMINED)
            {
                ATTrackingStatusBinding.RequestAuthorizationTracking();
                while (ATTrackingStatusBinding.GetAuthorizationTrackingStatus() == ATTrackingStatusBinding.AuthorizationTrackingStatus.NOT_DETERMINED)
                    yield return null;
            }
#endif
            yield return null;
            SetConsent(consent);
            LevelPlayPrivacySettings.SetCOPPA(config.childDirected);
            LevelPlay.OnInitSuccess += OnInitialised;
            LevelPlay.OnInitFailed += OnInitFailed;
            LevelPlay.Init(keys.appKey);
        }

        public void SetConsent(AdConsent consent)
        {
            var personalized = consent == AdConsent.Personalized && !config.childDirected;
            LevelPlayPrivacySettings.SetGDPRConsent(personalized);
            LevelPlayPrivacySettings.SetCCPA(!personalized);
        }

        void OnInitFailed(LevelPlayInitError error)
        {
            Debug.LogWarning("Ads failed to start: " + error.ErrorMessage);
            LevelPlay.OnInitSuccess -= OnInitialised;
            LevelPlay.OnInitFailed -= OnInitFailed;
            started = false;
        }

        void OnInitialised(LevelPlayConfiguration _)
        {
            LevelPlay.OnInitSuccess -= OnInitialised;
            LevelPlay.OnInitFailed -= OnInitFailed;
            initialised = true;

            if (keys.rewardedUnit.Length > 0)
            {
                rewarded = new LevelPlayRewardedAd(keys.rewardedUnit);
                rewarded.OnAdLoaded += OnRewardedLoaded;
                rewarded.OnAdLoadFailed += OnRewardedLoadFailed;
                rewarded.OnAdRewarded += OnRewarded;
                rewarded.OnAdClosed += OnRewardedClosed;
                rewarded.OnAdDisplayFailed += OnRewardedDisplayFailed;
                rewarded.LoadAd();
            }
            if (keys.interstitialUnit.Length > 0)
            {
                interstitial = new LevelPlayInterstitialAd(keys.interstitialUnit);
                interstitial.OnAdLoaded += OnInterstitialLoaded;
                interstitial.OnAdLoadFailed += OnInterstitialLoadFailed;
                interstitial.OnAdClosed += OnInterstitialClosed;
                interstitial.OnAdDisplayFailed += OnInterstitialDisplayFailed;
                interstitial.LoadAd();
            }
            UpdateBanner();
        }

        public void ShowRewarded(Action earned, Action closed)
        {
            if (!RewardedReady) { closed(); return; }
            onEarned = earned;
            onRewardedClosed = closed;
            rewarded.ShowAd(keys.placement);
        }

        public void ShowInterstitial(Action closed)
        {
            if (!InterstitialReady) { closed(); return; }
            onInterstitialClosed = closed;
            interstitial.ShowAd(keys.placement);
        }

        void OnRewardedLoaded(LevelPlayAdInfo _)
        {
            rewardedRetry = FirstRetry;
            RewardedReadyChanged?.Invoke();
        }

        void OnRewardedLoadFailed(LevelPlayAdError _)
        {
            Invoke(nameof(LoadRewarded), rewardedRetry);
            rewardedRetry = Mathf.Min(rewardedRetry * 2f, LongestRetry);
        }

        // May arrive before or after OnAdClosed, so it never depends on that order.
        void OnRewarded(LevelPlayAdInfo _, LevelPlayReward __) => Take(ref onEarned)?.Invoke();

        void OnRewardedClosed(LevelPlayAdInfo _) => FinishRewarded();

        void OnRewardedDisplayFailed(LevelPlayAdInfo _, LevelPlayAdError __)
        {
            onEarned = null;
            FinishRewarded();
        }

        void FinishRewarded()
        {
            Take(ref onRewardedClosed)?.Invoke();
            LoadRewarded();
            RewardedReadyChanged?.Invoke();
        }

        void OnInterstitialLoaded(LevelPlayAdInfo _) => interstitialRetry = FirstRetry;

        void OnInterstitialLoadFailed(LevelPlayAdError _)
        {
            Invoke(nameof(LoadInterstitial), interstitialRetry);
            interstitialRetry = Mathf.Min(interstitialRetry * 2f, LongestRetry);
        }

        void OnInterstitialClosed(LevelPlayAdInfo _) => FinishInterstitial();
        void OnInterstitialDisplayFailed(LevelPlayAdInfo _, LevelPlayAdError __) => FinishInterstitial();

        void FinishInterstitial()
        {
            Take(ref onInterstitialClosed)?.Invoke();
            LoadInterstitial();
        }

        void LoadRewarded() => rewarded?.LoadAd();
        void LoadInterstitial() => interstitial?.LoadAd();

        public void SetBannerWanted(bool wanted)
        {
            bannerWanted = wanted;
            UpdateBanner();
        }

        void UpdateBanner()
        {
            if (bannerWanted && banner == null && initialised && keys.bannerUnit.Length > 0)
            {
                var settings = new LevelPlayBannerAd.Config.Builder()
                    .SetSize(LevelPlayAdSize.BANNER)
                    .SetPosition(LevelPlayBannerPosition.BottomCenter)
                    .SetRespectSafeArea(true)
                    .SetDisplayOnLoad(false)
                    .SetPlacementName(keys.placement)
                    .Build();
                banner = new LevelPlayBannerAd(keys.bannerUnit, settings);
                banner.OnAdLoaded += OnBannerLoaded;
                banner.OnAdLoadFailed += OnBannerLoadFailed;
            }
            if (bannerWanted && banner != null && !bannerLoaded && !IsInvoking(nameof(LoadBanner))) LoadBanner();
            if (banner == null || !bannerLoaded) return;
            if (bannerWanted) { banner.ShowAd(); banner.ResumeAutoRefresh(); }
            else { banner.HideAd(); banner.PauseAutoRefresh(); }
            BannerVisibleChanged?.Invoke(bannerWanted);
        }

        void OnBannerLoaded(LevelPlayAdInfo _)
        {
            if (bannerLoaded) return;
            bannerLoaded = true;
            CancelInvoke(nameof(LoadBanner));
            UpdateBanner();
        }

        void OnBannerLoadFailed(LevelPlayAdError error)
        {
            Debug.LogWarning($"Banner failed to load: {error.ErrorCode} {error.ErrorMessage}");
            if (bannerLoaded) return; // a failed refresh; LevelPlay keeps the old banner and refreshes again
            CancelInvoke(nameof(LoadBanner));
            Invoke(nameof(LoadBanner), bannerRetry);
            bannerRetry = Mathf.Min(bannerRetry * 2f, LongestRetry);
        }

        void LoadBanner()
        {
            if (banner == null || bannerLoaded || !bannerWanted) return;
            Invoke(nameof(LoadBanner), BannerTimeout);
            banner.LoadAd();
        }

        static Action Take(ref Action action)
        {
            var taken = action;
            action = null;
            return taken;
        }

        void OnDestroy()
        {
            LevelPlay.OnInitSuccess -= OnInitialised;
            LevelPlay.OnInitFailed -= OnInitFailed;
            if (rewarded != null)
            {
                rewarded.OnAdLoaded -= OnRewardedLoaded;
                rewarded.OnAdLoadFailed -= OnRewardedLoadFailed;
                rewarded.OnAdRewarded -= OnRewarded;
                rewarded.OnAdClosed -= OnRewardedClosed;
                rewarded.OnAdDisplayFailed -= OnRewardedDisplayFailed;
                rewarded.DestroyAd();
            }
            if (interstitial != null)
            {
                interstitial.OnAdLoaded -= OnInterstitialLoaded;
                interstitial.OnAdLoadFailed -= OnInterstitialLoadFailed;
                interstitial.OnAdClosed -= OnInterstitialClosed;
                interstitial.OnAdDisplayFailed -= OnInterstitialDisplayFailed;
                interstitial.DestroyAd();
            }
            if (banner != null)
            {
                banner.OnAdLoaded -= OnBannerLoaded;
                banner.OnAdLoadFailed -= OnBannerLoadFailed;
                banner.DestroyAd();
            }
        }
    }
}
#endif
