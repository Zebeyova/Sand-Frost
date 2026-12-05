using System;
using System.Collections;
using System.Collections.Generic;
using UnityEngine;

namespace Assets.Scripts.TrackSystem
{
    public class PatchManager : MonoBehaviour
    {
        public static PatchManager Instance { get; private set; }

        [Header("Tile Settings")]
        public float patchSize = 16f;
        [Min(0f)] public float thickness = 0.125f;
        [Min(0f)] public float surfaceOffset = 0.002f;
        public int meshResolution = 64;
        public int texResolution = 128;

        [Header("Surface")]
        public Shader sandSurfaceShader;
        public Shader snowSurfaceShader;
        public LayerMask groundMask;

        [Header("Displacement")]
        [Min(0f)] public float depressionHeight = 0.06f;
        [Min(0f)] public float ridgeHeight = 0.05f;
        [Range(0f, 1f)] public float ridgeStrength = 0.8f;

        [Header("Fade")]
        [Min(0.01f)] public float fadeHalfLife = 20f;
        [Min(0.01f)] public float fadeInterval = 0.1f;

        [Header("Memory")]
        [Range(4, 64)] public int maxActivePatches = 25;

        [Header("PreLoad")]
        [Min(0)] public int preloadRadius = 1;
        [Min(1)] public int patchesPerFrame = 1;

        private readonly Queue<Vector2Int> _pendingPatches = new();
        private readonly HashSet<Vector2Int> _pendingPatchSet = new();
        private Vector2Int _queuedCenter;
        private bool _hasQueuedCenter;

        private readonly Dictionary<Vector2Int, Patch> _patches = new();
        private Transform _player;
        private bool _readyForFootprints;

        public bool IsConfigured => patchSize > 0f && sandSurfaceShader != null && maxActivePatches > 0;
        public bool IsReadyForFootprints => _readyForFootprints;

        public void SetPlayer(Transform target)
        {
            _player = target;
        }

        public IEnumerator PreloadAround(Vector3 worldPosition)
        {
            if (!isActiveAndEnabled || !IsConfigured) yield break;

            _readyForFootprints = false;
            _pendingPatches.Clear();
            _pendingPatchSet.Clear();

            float warningTime = Time.realtimeSinceStartup + 30f;
            bool warned = false;
            while (!HasGroundAt(worldPosition))
            {
                if (!warned && Time.realtimeSinceStartup >= warningTime)
                {
                    Debug.LogWarning("[SandPatchManager] 出生点下方的地形仍未加载，沙地 Mesh 和角色继续等待。", this);
                    warned = true;
                }

                yield return null;
            }

            Vector2Int center = WorldToPatchCoordinate(worldPosition);
            _queuedCenter = center;
            int createdThisFrame = 0;
            int created = 0;
            int batchSize = Mathf.Max(1, patchesPerFrame);

            for (int ring = 0; ring <= preloadRadius && created < maxActivePatches; ring++)
            {
                for (int z = -ring; z <= ring && created < maxActivePatches; z++)
                {
                    for (int x = -ring; x <= ring && created < maxActivePatches; x++)
                    {
                        if (Mathf.Max(Mathf.Abs(x), Mathf.Abs(z)) != ring) continue;

                        Vector2Int coordinate = new(center.x + x, center.y + z);
                        if (GetOrCreatePatch(coordinate) == null) yield break;

                        created++;
                        createdThisFrame++;
                        if (createdThisFrame < batchSize) continue;

                        createdThisFrame = 0;
                        yield return null;
                    }
                }
            }

            _hasQueuedCenter = true;
            _readyForFootprints = true;
        }

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
        }

        void Update()
        {
            if (!_readyForFootprints) return;

            QueuePatchesAroundPlayer();

            int created = 0;
            int batchSize = Mathf.Max(1, patchesPerFrame);
            while (created < batchSize && _pendingPatches.Count > 0)
            {
                var coordinate = _pendingPatches.Dequeue();
                _pendingPatchSet.Remove(coordinate);
                GetOrCreatePatch(coordinate);
                created++;
            }
        }

        private bool HasGroundAt(Vector3 worldPosition)
        {
            foreach (Terrain terrain in Terrain.activeTerrains)
            {
                if (terrain == null || terrain.terrainData == null) continue;

                Vector3 local = terrain.transform.InverseTransformPoint(worldPosition);
                Vector3 size = terrain.terrainData.size;
                if (local.x >= 0f && local.x <= size.x && local.z >= 0f && local.z <= size.z)
                    return true;
            }

            int mask = groundMask.value != 0 ? groundMask.value : Physics.DefaultRaycastLayers;
            Vector3 origin = new(worldPosition.x, 10000f, worldPosition.z);
            return Physics.Raycast(origin, Vector3.down, out _, 20000f, mask, QueryTriggerInteraction.Ignore);
        }

        private void QueuePatchesAroundPlayer()
        {
            if (_player == null || patchSize <= 0f || sandSurfaceShader == null) return;

            Vector2Int center = WorldToPatchCoordinate(_player.position);

            if (_hasQueuedCenter && center == _queuedCenter) return;

            _queuedCenter = center;
            _hasQueuedCenter = true;
            _pendingPatches.Clear();
            _pendingPatchSet.Clear();

            for (int ring = 0; ring <= preloadRadius; ring++)
            {
                for (int z = -ring; z <= ring; z++)
                {
                    for (int x = -ring; x <= ring; x++)
                    {
                        if (Mathf.Max(Mathf.Abs(x), Mathf.Abs(z)) != ring) continue;

                        Vector2Int coordinate = new(center.x + x, center.y + z);

                        if (_patches.ContainsKey(coordinate) || !_pendingPatchSet.Add(coordinate)) continue;
                        _pendingPatches.Enqueue(coordinate);
                    }
                }
            }
        }


        public void AddFootprint(Vector3 position, Vector3 forward, Vector3 surfaceNormal, float width, float length, float strength)
        {
            Patch patch = GetOrCreatePatch(WorldToPatchCoordinate(position));

            if (patch == null) return;
            patch.AddFootTrack(position, forward, surfaceNormal, width, length, strength);
        }

        private Vector2Int WorldToPatchCoordinate(Vector3 worldPosition)
        {
            Vector3 localPosition = transform.InverseTransformPoint(worldPosition);
            return new Vector2Int(Mathf.FloorToInt(localPosition.x / patchSize), Mathf.FloorToInt(localPosition.z / patchSize));
        }

        private Patch GetOrCreatePatch(Vector2Int coordinate)//todo: 使用对象池复用地块，优化性能开销
        {
            if (sandSurfaceShader == null) return null;
            if (_patches.TryGetValue(coordinate, out Patch sandPatch)) return sandPatch;
            if (_patches.Count >= maxActivePatches) RemoveFarthestPatch();

            GameObject go = new($"SandPatch_{coordinate.x}_{coordinate.y}");
            go.transform.SetParent(transform, false);
            go.transform.SetLocalPositionAndRotation(new(coordinate.x * patchSize, 0f, coordinate.y * patchSize), Quaternion.identity);
            go.transform.localScale = Vector3.one;

            Patch patch = go.AddComponent<Patch>();
            float maxDepression = Mathf.Max(0f, thickness - 0.002f);
            float effectiveDepression = Mathf.Min(depressionHeight, maxDepression);
            patch.Initialize(coordinate, patchSize, meshResolution, texResolution, snowSurfaceShader, groundMask, surfaceOffset, thickness, effectiveDepression, ridgeHeight, ridgeStrength);

            _patches.Add(coordinate, patch);
            return patch;
        }

        private void RemoveFarthestPatch()
        {
            if (_patches.Count == 0) return;

            Vector3 reference = _player != null ? _player.position : Vector3.zero;
            Vector2Int farthest = default;
            float maxDistance = -1f;

            foreach (KeyValuePair<Vector2Int, Patch> pair in _patches)
            {
                Vector3 localCenter = new((pair.Key.x + 0.5f) * patchSize, 0f, (pair.Key.y + 0.5f) * patchSize);
                Vector3 worldCenter = transform.TransformPoint(localCenter);
                worldCenter.y = reference.y;
                float distance = (worldCenter - reference).sqrMagnitude;
                if (distance <= maxDistance) continue;

                maxDistance = distance;
                farthest = pair.Key;
            }

            if (!_patches.Remove(farthest, out Patch patch)) return;
            if (patch != null) Destroy(patch.gameObject);
        }

        private void OnDestroy()
        {
            if (Instance == this) Instance = null;
        }
    }
}
