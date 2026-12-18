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
        public Shader footprintBrushShader;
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
        [Min(1)] public int meshRowsPerFrame = 8;

        private struct PendingFootprint
        {
            public Vector2Int Coordinate;
            public Vector3 Position;
            public Vector3 Forward;
            public Vector3 SurfaceNormal;
            public float Width;
            public float Length;
            public float Strength;
        }

        private readonly Queue<Vector2Int> _pendingPatches = new();
        private readonly HashSet<Vector2Int> _pendingPatchSet = new();
        private readonly HashSet<Vector2Int> _initializingPatchSet = new();
        private readonly List<PendingFootprint> _pendingFootprints = new(128);
        private Vector2Int _queuedCenter;
        private bool _hasQueuedCenter;

        private readonly Dictionary<Vector2Int, Patch> _patches = new();
        private readonly Stack<Patch> _patchPool = new();
        private Transform _player;
        private Terrain[] _terrainSnapshot = Array.Empty<Terrain>();
        private float _nextTerrainRefreshTime;
        private bool _readyForFootprints;
        private bool _isProcessingPendingPatches;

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

            RefreshTerrainSnapshot();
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
                        if (!_patches.ContainsKey(coordinate))
                            yield return InitializePatch(coordinate);

                        if (!_patches.ContainsKey(coordinate)) yield break;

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
            RefreshTerrainSnapshot();
        }

        void Update()
        {
            if (Time.realtimeSinceStartup >= _nextTerrainRefreshTime)
                RefreshTerrainSnapshot();

            if (!_readyForFootprints) return;

            QueuePatchesAroundPlayer();
            if (!_isProcessingPendingPatches && _pendingPatches.Count > 0)
                StartCoroutine(ProcessPendingPatches());
        }

        private bool HasGroundAt(Vector3 worldPosition)
        {
            foreach (Terrain terrain in _terrainSnapshot)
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
            RefreshTerrainSnapshot();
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

                        QueuePatch(coordinate);
                    }
                }
            }

            for (int i = 0; i < _pendingFootprints.Count; i++)
                QueuePatch(_pendingFootprints[i].Coordinate);
        }


        public void AddFootprint(Vector3 position, Vector3 forward, Vector3 surfaceNormal, float width, float length, float strength)
        {
            Vector2Int coordinate = WorldToPatchCoordinate(position);
            if (_patches.TryGetValue(coordinate, out Patch patch) && patch != null && patch.IsInitialized)
            {
                patch.AddFootTrack(position, forward, surfaceNormal, width, length, strength, footprintBrushShader);
                return;
            }

            _pendingFootprints.Add(new PendingFootprint
            {
                Coordinate = coordinate,
                Position = position,
                Forward = forward,
                SurfaceNormal = surfaceNormal,
                Width = width,
                Length = length,
                Strength = strength
            });
            QueuePatch(coordinate);
        }

        private Vector2Int WorldToPatchCoordinate(Vector3 worldPosition)
        {
            Vector3 localPosition = transform.InverseTransformPoint(worldPosition);
            return new Vector2Int(Mathf.FloorToInt(localPosition.x / patchSize), Mathf.FloorToInt(localPosition.z / patchSize));
        }

        private void QueuePatch(Vector2Int coordinate)
        {
            if (sandSurfaceShader == null || _patches.ContainsKey(coordinate) ||
                _initializingPatchSet.Contains(coordinate) || !_pendingPatchSet.Add(coordinate))
                return;

            _pendingPatches.Enqueue(coordinate);
        }

        private IEnumerator ProcessPendingPatches()
        {
            _isProcessingPendingPatches = true;
            try
            {
                int initialized = 0;
                int batchSize = Mathf.Max(1, patchesPerFrame);
                while (_pendingPatches.Count > 0 && initialized < batchSize)
                {
                    Vector2Int coordinate = _pendingPatches.Dequeue();
                    _pendingPatchSet.Remove(coordinate);
                    if (_patches.ContainsKey(coordinate) || _initializingPatchSet.Contains(coordinate))
                        continue;

                    yield return InitializePatch(coordinate);
                    initialized++;
                }
            }
            finally
            {
                _isProcessingPendingPatches = false;
            }
        }

        private IEnumerator InitializePatch(Vector2Int coordinate)
        {
            if (sandSurfaceShader == null || _patches.ContainsKey(coordinate) ||
                !_initializingPatchSet.Add(coordinate))
                yield break;

            if (_patches.Count >= maxActivePatches) RemoveFarthestPatch();

            Patch patch;
            GameObject go;
            if (_patchPool.Count > 0)
            {
                patch = _patchPool.Pop();
                go = patch.gameObject;
            }
            else
            {
                go = new GameObject();
                patch = go.AddComponent<Patch>();
            }

            go.SetActive(false);
            go.transform.SetParent(transform, false);
            go.transform.SetLocalPositionAndRotation(new(coordinate.x * patchSize, 0f, coordinate.y * patchSize), Quaternion.identity);
            go.transform.localScale = Vector3.one;

            float maxDepression = Mathf.Max(0f, thickness - 0.002f);
            float effectiveDepression = Mathf.Min(depressionHeight, maxDepression);
            bool initialized = false;
            try
            {
                yield return patch.Initialize(
                    patchSize,
                    meshResolution,
                    texResolution,
                    snowSurfaceShader,
                    groundMask,
                    _terrainSnapshot,
                    surfaceOffset,
                    thickness,
                    effectiveDepression,
                    ridgeHeight,
                    meshRowsPerFrame);

                if (patch == null) yield break;

                go.SetActive(true);
                _patches.Add(coordinate, patch);
                FlushPendingFootprints(coordinate, patch);
                initialized = true;
            }
            finally
            {
                _initializingPatchSet.Remove(coordinate);
                if (!initialized && patch != null)
                {
                    patch.gameObject.SetActive(false);
                    _patchPool.Push(patch);
                }
            }
        }

        private void RefreshTerrainSnapshot()
        {
            _terrainSnapshot = Terrain.activeTerrains;
            _nextTerrainRefreshTime = Time.realtimeSinceStartup + 0.5f;
        }

        private void FlushPendingFootprints(Vector2Int coordinate, Patch patch)
        {
            int writeIndex = 0;
            int count = _pendingFootprints.Count;
            for (int readIndex = 0; readIndex < count; readIndex++)
            {
                PendingFootprint footprint = _pendingFootprints[readIndex];
                if (footprint.Coordinate == coordinate)
                {
                    patch.AddFootTrack(
                        footprint.Position,
                        footprint.Forward,
                        footprint.SurfaceNormal,
                        footprint.Width,
                        footprint.Length,
                        footprint.Strength,
                        footprintBrushShader);
                }
                else
                {
                    _pendingFootprints[writeIndex++] = footprint;
                }
            }

            if (writeIndex < count)
                _pendingFootprints.RemoveRange(writeIndex, count - writeIndex);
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
            if (patch == null) return;

            patch.gameObject.SetActive(false);
            _patchPool.Push(patch);
        }

        private void OnDestroy()
        {
            if (Instance == this) Instance = null;
        }
    }
}
