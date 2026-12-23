using System.Linq;
using System.Text.RegularExpressions;
using NUnit.Framework;
using UnityEditor;
using UnityEngine;

namespace KI.Tests
{
    public sealed class CatalogTests
    {
        [Test]
        public void IdsAreUnique()
        {
            Assert.That(Catalog.AllIllusions.Select(i => i.Id), Is.Unique);
            Assert.That(Catalog.Packs.Select(p => p.Id), Is.Unique);
            Assert.That(Products.All, Is.Unique);
        }

        [Test]
        public void SeasonOneHoldsAllItsPacks()
        {
            var season = Catalog.Seasons.Single(s => s.Number == 1);
            Assert.That(season.Packs.Count, Is.EqualTo(14));
            Assert.That(Catalog.Packs.All(p => p.IsFree == (p.Season == null)));
            Assert.That(Catalog.Seasons.Select(s => s.Number), Is.Unique.And.Ordered.Descending);
        }

        [Test]
        public void EverythingRendersWithUrp()
        {
            var urp = UnityEngine.Rendering.GraphicsSettings.defaultRenderPipeline;
            Assert.That(urp, Is.Not.Null);
            for (var level = 0; level < QualitySettings.names.Length; level++)
                Assert.That(QualitySettings.GetRenderPipelineAssetAt(level), Is.EqualTo(urp), QualitySettings.names[level]);
            const string builtInSpriteMaterial = "fileID: 10754,";
            foreach (var scene in System.IO.Directory.GetFiles("Assets/Scenes", "*.unity"))
                Assert.That(System.IO.File.ReadAllText(scene), Does.Not.Contain(builtInSpriteMaterial), scene);
        }

        [Test]
        public void EveryIllusionHasTitleAndTip()
        {
            foreach (var illusion in Catalog.AllIllusions)
            {
                Assert.That(illusion.Title, Is.Not.Empty, illusion.Id);
                Assert.That(illusion.Tip, Is.Not.Empty, illusion.Id);
            }
        }

        [Test]
        public void ThereAreFreeAndPaidPacks()
        {
            Assert.That(Catalog.Packs.Count(p => p.IsFree), Is.EqualTo(2));
            Assert.That(Catalog.Packs.Count(p => !p.IsFree), Is.GreaterThanOrEqualTo(10));
            Assert.That(Catalog.Packs.All(p => p.Illusions.Count >= 6));
        }

        [Test]
        public void ProductIdsAreValidInBothStores()
        {
            foreach (var id in Products.All)
                Assert.That(Regex.IsMatch(id, "^[a-z0-9][a-z0-9.]{0,99}$"), id);
        }

        [Test]
        public void StoreSetupGuideListsEveryProduct()
        {
            var listed = Regex.Matches(System.IO.File.ReadAllText("Docs/STORE_SETUP.md"), @"^\| `([^`]+)`", RegexOptions.Multiline)
                .Cast<Match>().Select(m => m.Groups[1].Value);
            Assert.That(listed, Is.EquivalentTo(Products.All));
        }

        [Test]
        public void ClassicScenesAreInTheBuild()
        {
            var scenes = EditorBuildSettings.scenes.Where(s => s.enabled)
                .Select(s => System.IO.Path.GetFileNameWithoutExtension(s.path)).ToList();
            Assert.That(scenes[0], Is.EqualTo("MainMenu"));
            foreach (var illusion in Catalog.AllIllusions.Where(i => i.Scene != null))
                Assert.That(scenes, Does.Contain(illusion.Scene));
        }

        [Test]
        public void EveryShaderCompiles()
        {
            foreach (var illusion in Catalog.AllIllusions)
            {
                var shader = Resources.Load<Shader>(illusion.ShaderPath);
                Assert.That(shader, Is.Not.Null, illusion.ShaderPath);
                var errors = ShaderUtil.GetShaderMessages(shader)
                    .Where(m => m.severity == UnityEditor.Rendering.ShaderCompilerMessageSeverity.Error)
                    .Select(m => m.message).ToArray();
                Assert.That(errors, Is.Empty, illusion.Id);
            }
        }

        [Test]
        public void ReleaseConfigExists() =>
            Assert.That(Resources.Load<MonetizationConfig>("MonetizationConfig"), Is.Not.Null);
    }
}
