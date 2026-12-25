using System.Collections.Generic;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Assets.Scripts.TrackSystem
{
    /// <summary>Switches streamed terrain surface layers between their original maps and the snow maps.</summary>
    public sealed class DistantTerrainSnowToggle : MonoBehaviour
    {
        [SerializeField] private Texture2D snowAlbedo;
        [SerializeField] private Texture2D snowNormal;
        [SerializeField] private Key toggleKey = Key.C;

        private readonly Dictionary<TerrainLayer, LayerTextures> _originalTextures = new();
        private readonly HashSet<TerrainLayer> _snowLayers = new();
        private bool _snowEnabled;

        private readonly struct LayerTextures
        {
            public readonly Texture2D Diffuse;
            public readonly Texture2D Normal;

            public LayerTextures(Texture2D diffuse, Texture2D normal)
            {
                Diffuse = diffuse;
                Normal = normal;
            }
        }

        private void Update()
        {
            if (Keyboard.current != null && Keyboard.current[toggleKey].wasPressedThisFrame)
                SetSnowEnabled(!_snowEnabled);

            ApplyToLoadedTerrains();
        }

        private void Start()
        {
            PatchManager.Instance?.SetSnowEnabled(_snowEnabled);
        }

        private void SetSnowEnabled(bool enabled)
        {
            _snowEnabled = enabled;
            PatchManager.Instance?.SetSnowEnabled(enabled);
            ApplyToLoadedTerrains();
        }

        private void ApplyToLoadedTerrains()
        {
            Terrain[] terrains = Terrain.activeTerrains;
            for (int i = 0; i < terrains.Length; i++)
            {
                Terrain terrain = terrains[i];
                if (terrain == null || terrain.terrainData == null) continue;

                TerrainLayer[] layers = terrain.terrainData.terrainLayers;
                for (int j = 0; j < layers.Length; j++)
                {
                    TerrainLayer layer = layers[j];
                    if (layer == null) continue;

                    if (!_originalTextures.ContainsKey(layer))
                        _originalTextures.Add(layer, new LayerTextures(layer.diffuseTexture, layer.normalMapTexture));

                    if (_snowEnabled && snowAlbedo != null)
                    {
                        _snowLayers.Add(layer);
                        layer.diffuseTexture = snowAlbedo;
                        if (snowNormal != null) layer.normalMapTexture = snowNormal;
                    }
                    else if (_originalTextures.TryGetValue(layer, out LayerTextures original))
                    {
                        layer.diffuseTexture = original.Diffuse;
                        layer.normalMapTexture = original.Normal;
                        _snowLayers.Remove(layer);
                    }
                }
            }
        }

        private void OnDestroy()
        {
            foreach (TerrainLayer layer in _snowLayers)
            {
                if (layer == null || !_originalTextures.TryGetValue(layer, out LayerTextures original)) continue;
                layer.diffuseTexture = original.Diffuse;
                layer.normalMapTexture = original.Normal;
            }
        }
    }
}
