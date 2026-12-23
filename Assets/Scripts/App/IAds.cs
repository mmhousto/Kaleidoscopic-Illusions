using System;

namespace KI
{
    public interface IAds
    {
        bool RewardedReady { get; }
        bool InterstitialReady { get; }
        event Action RewardedReadyChanged;
        /// <summary>True while a banner covers the bottom of the screen.</summary>
        event Action<bool> BannerVisibleChanged;

        void Begin(AdConsent consent);
        void SetConsent(AdConsent consent);
        void ShowRewarded(Action earned, Action closed);
        void ShowInterstitial(Action closed);
        void SetBannerWanted(bool wanted);
    }

    /// <summary>Used when no ad keys are configured. Nothing shows and no reward is given.</summary>
    public sealed class NoAds : IAds
    {
        public bool RewardedReady => false;
        public bool InterstitialReady => false;
        public event Action RewardedReadyChanged { add { } remove { } }
        public event Action<bool> BannerVisibleChanged { add { } remove { } }
        public void Begin(AdConsent consent) { }
        public void SetConsent(AdConsent consent) { }
        public void ShowRewarded(Action earned, Action closed) => closed();
        public void ShowInterstitial(Action closed) => closed();
        public void SetBannerWanted(bool wanted) { }
    }

#if UNITY_EDITOR
    /// <summary>Editor-only ads that finish instantly. Compiled out of every player build.</summary>
    public sealed class SimulatedAds : IAds
    {
        public bool Started { get; private set; }
        public bool Earn = true;
        public int InterstitialsShown { get; private set; }
        public int RewardedShown { get; private set; }
        public bool BannerWanted { get; private set; }

        public bool RewardedReady => Started;
        public bool InterstitialReady => Started;
        public event Action RewardedReadyChanged;
        public event Action<bool> BannerVisibleChanged;

        public void Begin(AdConsent consent)
        {
            Started = true;
            RewardedReadyChanged?.Invoke();
            BannerVisibleChanged?.Invoke(BannerWanted);
        }

        public void SetConsent(AdConsent consent) { }

        public void ShowRewarded(Action earned, Action closed)
        {
            RewardedShown++;
            if (Earn) earned();
            closed();
        }

        public void ShowInterstitial(Action closed)
        {
            InterstitialsShown++;
            closed();
        }

        public void SetBannerWanted(bool wanted)
        {
            BannerWanted = wanted;
            if (Started) BannerVisibleChanged?.Invoke(wanted);
        }
    }
#endif
}
