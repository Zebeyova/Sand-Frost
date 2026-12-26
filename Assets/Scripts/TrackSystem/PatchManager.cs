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
        [Tooltip("向地面下方延伸的网格底面深度，与雪层厚度属性不同。")]
        [Min(0f)] public float meshBottomDepth = 0.125f;
        [Min(0f)] public float surfaceOffset = 0.002f;
        public int meshResolution = 64;
        [Tooltip("每边轨迹采样间隔数。相邻地块共用边界位置，因此贴图边长为间隔数加一。")]
        public int texResolution = 128;

        [Header("Surface")]
        public Shader snowSurfaceShader;
        public Shader sandSurfaceShader;
        public Material footprintBrushMaterial;
        public LayerMask groundMask;
        public bool snowEnabled;

        [Header("Snow Surface Parameters")]
        [Min(0.01f)] public float snowThickness = 0.25f;
        [Min(0f)] public float snowAmplitude = 0.04f;
        [Min(0f)] public float trackDepth = 0.12f;
        [Min(0f)] public float ridgeHeight = 0.02f;
        [Range(0f, 2f)] public float normalStrength = 0.5f;

        [Header("Track Brush")]
        [Range(0f, 1f)] public float ridgeStrength = 0.8f;
        [Range(0.01f, 0.5f)] public float trackEdgeSoftness = 0.15f;

        [Header("Memory")]
        [Range(4, 64)] public int maxActivePatches = 25;

        [Header("PreLoad")]
        [Min(0)] public int preloadRadius = 1;
        [Min(1)] public int patchesPerFrame = 1;
        [Min(1)] public int meshRowsPerFrame = 8;

        private struct PendingTrackSegment
        {
            public Vector2Int Coordinate;
            public Vector3 Start;
            public Vector3 End;
            public float Width;
            public float Strength;
            public float RidgeStrength;
            public float EdgeSoftness;
        }

        private readonly Queue<Vector2Int> _pendingPatches = new();
        private readonly HashSet<Vector2Int> _pendingPatchSet = new();
        private readonly HashSet<Vector2Int> _initializingPatchSet = new();
        private readonly List<PendingTrackSegment> _pendingTracks = new(128);
        private Vector2Int _queuedCenter;
        private bool _hasQueuedCenter;

        private readonly Dictionary<Vector2Int, Patch> _patches = new();
        private readonly Stack<Patch> _patchPool = new();
        private Transform _player;
        private Terrain[] _terrainSnapshot = Array.Empty<Terrain>();
        private float _nextTerrainRefreshTime;
        private bool _readyForFootprints;
        private bool _isProcessingPendingPatches;

        public bool IsConfigured => patchSize > 0f && snowSurfaceShader != null && sandSurfaceShader != null && maxActivePatches > 0;
        public bool IsReadyForFootprints => _readyForFootprints;

        public void SetPlayer(Transform target)
        {
            _player = target;
        }

        public void SetSnowEnabled(bool enabled)
        {
            snowEnabled = enabled;
            foreach (Patch patch in _patches.Values)
                if (patch != null) patch.SetSnowEnabled(enabled);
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

            FlushReadyTracks();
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
            if (_player == null || !IsConfigured) return;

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

            for (int i = 0; i < _pendingTracks.Count; i++)
                QueuePatch(_pendingTracks[i].Coordinate);
        }


        public bool AddTrackSegment(Vector3 start, Vector3 end, float width, float strength)
        {
            if (!IsConfigured || !_readyForFootprints || footprintBrushMaterial == null || width <= 0f || strength <= 0f)
                return false;

            // A capsule covers the full segment. Send both original endpoints to every affected patch.
            Vector3 localStart = transform.InverseTransformPoint(start);
            Vector3 localEnd = transform.InverseTransformPoint(end);
            float softness = Mathf.Clamp(trackEdgeSoftness, 0.01f, 0.5f);
            float outerRadius = Mathf.Max(0.005f, width * 0.5f) * (1f + softness);
            Vector3 scale = transform.lossyScale;

            float paddingX = outerRadius / Mathf.Max(Mathf.Abs(scale.x), 0.0001f) + patchSize / Mathf.Max(64, texResolution);
            float paddingZ = outerRadius / Mathf.Max(Mathf.Abs(scale.z), 0.0001f) + patchSize / Mathf.Max(64, texResolution);
            int minX = Mathf.FloorToInt((Mathf.Min(localStart.x, localEnd.x) - paddingX) / patchSize);
            int maxX = Mathf.FloorToInt((Mathf.Max(localStart.x, localEnd.x) + paddingX) / patchSize);
            int minZ = Mathf.FloorToInt((Mathf.Min(localStart.z, localEnd.z) - paddingZ) / patchSize);
            int maxZ = Mathf.FloorToInt((Mathf.Max(localStart.z, localEnd.z) + paddingZ) / patchSize);

            for (int z = minZ; z <= maxZ; z++)
            {
                for (int x = minX; x <= maxX; x++)
                {
                    PendingTrackSegment segment = new()
                    {
                        Coordinate = new Vector2Int(x, z),
                        Start = start,
                        End = end,
                        Width = width,
                        Strength = Mathf.Clamp01(strength),
                        RidgeStrength = Mathf.Clamp01(ridgeStrength),
                        EdgeSoftness = softness
                    };
                    if (_patches.TryGetValue(segment.Coordinate, out Patch patch) && TryDrawSegment(patch, segment))
                        continue;

                    _pendingTracks.Add(segment);
                    QueuePatch(segment.Coordinate);
                }
            }
            return true;
        }

        private bool TryDrawSegment(Patch patch, PendingTrackSegment segment)
        {
            return patch != null && patch.IsInitialized && patch.AddTrackSegment(segment.Start, segment.End,
                segment.Width, segment.Strength, segment.RidgeStrength, segment.EdgeSoftness, footprintBrushMaterial);
        }

        private Vector2Int WorldToPatchCoordinate(Vector3 worldPosition)
        {
            Vector3 localPosition = transform.InverseTransformPoint(worldPosition);
            return new Vector2Int(Mathf.FloorToInt(localPosition.x / patchSize), Mathf.FloorToInt(localPosition.z / patchSize));
        }

        private void QueuePatch(Vector2Int coordinate)
        {
            if (!IsConfigured || _patches.ContainsKey(coordinate) ||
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
            if (!IsConfigured || _patches.ContainsKey(coordinate) || !_initializingPatchSet.Add(coordinate))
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

            bool initialized = false;
            try
            {
                yield return patch.Initialize(patchSize, meshResolution, texResolution, snowSurfaceShader, sandSurfaceShader, groundMask,
                    _terrainSnapshot, surfaceOffset, meshBottomDepth, snowThickness, snowAmplitude, trackDepth,
                    ridgeHeight, normalStrength, meshRowsPerFrame, snowEnabled);

                if (patch == null) yield break;

                // Snow mode may change while the mesh and its buffers are being built.
                patch.SetSnowEnabled(snowEnabled);
                go.SetActive(true);
                _patches.Add(coordinate, patch);
                FlushReadyTracks();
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

        private void FlushReadyTracks()
        {
            int writeIndex = 0;
            int count = _pendingTracks.Count;
            for (int readIndex = 0; readIndex < count; readIndex++)
            {
                PendingTrackSegment segment = _pendingTracks[readIndex];
                if (_patches.TryGetValue(segment.Coordinate, out Patch patch) && TryDrawSegment(patch, segment))
                    continue;

                _pendingTracks[writeIndex++] = segment;
            }

            if (writeIndex < count)
                _pendingTracks.RemoveRange(writeIndex, count - writeIndex);
        }

        private void RemoveFarthestPatch()
        {
            if (_patches.Count == 0) return;

            Vector3 reference = _player != null ? _player.position : Vector3.zero;
            Vector2Int farthest = default;
            float maxDistance = -1f;

            // At the 3x3 budget, a retained corner can be farther than an outgoing neighbour.
            // Prefer eviction outside the new window so an existing track is not cleared on a tile change.
            bool foundOutside = false;
            foreach (KeyValuePair<Vector2Int, Patch> pair in _patches)
            {
                bool outside = Mathf.Abs(pair.Key.x - _queuedCenter.x) > preloadRadius ||
                               Mathf.Abs(pair.Key.y - _queuedCenter.y) > preloadRadius;
                if (foundOutside && !outside) continue;
                if (outside && !foundOutside)
                {
                    foundOutside = true;
                    maxDistance = -1f;
                }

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
