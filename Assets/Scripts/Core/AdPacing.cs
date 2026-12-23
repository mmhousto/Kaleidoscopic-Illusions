namespace KI
{
    /// <summary>
    /// Decides when a full-screen ad may interrupt. Ads only ever run between
    /// illusions, never during one.
    /// </summary>
    public sealed class AdPacing
    {
        public const float FirstAdAfter = 90f;
        public const float SecondsBetweenAds = 180f;
        public const int IllusionsBetweenAds = 3;

        float? lastAd;
        int viewed;

        public void IllusionViewed() => viewed++;

        /// <summary>Rewarded ads count too, so nobody gets two ads in a row.</summary>
        public void AdShown(float now)
        {
            lastAd = now;
            viewed = 0;
        }

        public bool CanInterrupt(float now, bool adsRemoved) =>
            !adsRemoved
            && viewed >= IllusionsBetweenAds
            && now >= FirstAdAfter
            && (lastAd == null || now - lastAd.Value >= SecondsBetweenAds);
    }
}
