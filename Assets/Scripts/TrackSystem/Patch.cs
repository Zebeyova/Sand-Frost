using System.Collections;
using Base;
using UnityEngine;
using UnityEngine.Rendering;

namespace Assets.Scripts.TrackSystem
{
    [RequireComponent(typeof(MeshFilter), typeof(MeshRenderer))]
    public class Patch : MonoBehaviour
    {
        private float _patchSize;
        private float _surfaceOffset;
        private float _thickness;
        private float _footStepDepth;
        private float _ridgeHeight;
        private LayerMask _groundMask;
        private Mesh _mesh;
        private MeshRenderer _meshRenderer;
        private Material _surfaceMaterial;
        private RenderTexture[] _buffers;
        private int _readIndex;
        private Vector3 _lastPosition;
        private Vector3[] _vertices;
        private Vector3[] _normals;
        private Vector2[] _uvs;
        private int[] _triangles;
        private Vector3[] _heightData;
        private Vector3[] _normalData;
        private bool _isInitialized;
        public bool IsInitialized => _isInitialized;

        public IEnumerator Initialize(float patchSize, int meshResolution, int textureResolution, Shader surfaceShader, LayerMask groundMask, Terrain[] terrains, float surfaceOffset, float thickness, float depressionDepth, float ridgeHeight, int rowsPerFrame)
        {
            _isInitialized = false;
            _patchSize = patchSize;
            _groundMask = groundMask;
            _surfaceOffset = Mathf.Max(0f, surfaceOffset);
            _thickness = Mathf.Max(0f, thickness);
            _footStepDepth = Mathf.Max(0f, depressionDepth);
            _ridgeHeight = Mathf.Max(0f, ridgeHeight);
            _lastPosition = default;
            gameObject.name = "SandPatch";

            _meshRenderer = GetComponent<MeshRenderer>();
            _meshRenderer.enabled = false;
            _meshRenderer.shadowCastingMode = ShadowCastingMode.Off;
            _meshRenderer.receiveShadows = true;

            if (_mesh == null)
            {
                _mesh = new Mesh();
            }
            _mesh.name = "SandPatchMesh";
            _mesh.indexFormat = IndexFormat.UInt32;
            _mesh.MarkDynamic();

            MeshFilter meshFilter = GetComponent<MeshFilter>();
            meshFilter.sharedMesh = _mesh;

            if (_surfaceMaterial == null || _surfaceMaterial.shader != surfaceShader)
            {
                if (_surfaceMaterial != null)
                    Destroy(_surfaceMaterial);
                _surfaceMaterial = new Material(surfaceShader);
            }

            _surfaceMaterial.name = "SandSurface";

            yield return BuildGridMesh(meshResolution, rowsPerFrame, terrains);
            yield return CreateRenderTextures(textureResolution);
            yield return ClearRenderTextures();

            _meshRenderer.sharedMaterial = _surfaceMaterial;
            SnowSurfaceController.SetTexSize(_surfaceMaterial, patchSize);
            BindCurrentTexture();
            _isInitialized = true;
            _meshRenderer.enabled = true;
        }

        private IEnumerator BuildGridMesh(int resolution, int rowsPerFrame, Terrain[] terrains)
        {
            resolution = Mathf.Max(2, resolution);
            rowsPerFrame = Mathf.Max(1, rowsPerFrame);

            int rowSize = resolution + 1;
            int verticesPerLayer = rowSize * rowSize;
            int vertexCount = verticesPerLayer * 2;

            if (_heightData == null || _heightData.Length != verticesPerLayer)
            {
                _heightData = new Vector3[verticesPerLayer];
                _normalData = new Vector3[verticesPerLayer];
            }

            if (_vertices == null || _vertices.Length != vertexCount)
            {
                _vertices = new Vector3[vertexCount];
                _normals = new Vector3[vertexCount];
                _uvs = new Vector2[vertexCount];
                _triangles = new int[resolution * resolution * 12];
            }

            Vector3 minBounds = new(float.PositiveInfinity, float.PositiveInfinity, float.PositiveInfinity);
            Vector3 maxBounds = new(float.NegativeInfinity, float.NegativeInfinity, float.NegativeInfinity);

            for (int z = 0; z <= resolution; z++)
            {
                for (int x = 0; x <= resolution; x++)
                {
                    float u = x / (float)resolution;
                    float v = z / (float)resolution;

                    Vector3 localPosition = new(u * _patchSize, 0f, v * _patchSize);
                    Vector3 samplePosition = transform.TransformPoint(localPosition);
                    samplePosition.y = 10000f;

                    TrySampleSurface(samplePosition, terrains, out float surfaceHeight, out Vector3 surfaceNormal);

                    int index = z * rowSize + x;
                    _heightData[index] = new Vector3(samplePosition.x, surfaceHeight, samplePosition.z);
                    _normalData[index] = surfaceNormal.normalized;
                    Vector3 sampledWorldPosition = _heightData[index];
                    Vector3 topPosition = new(sampledWorldPosition.x, sampledWorldPosition.y + _surfaceOffset, sampledWorldPosition.z);
                    Vector3 bottomPosition = new(sampledWorldPosition.x, sampledWorldPosition.y - _thickness, sampledWorldPosition.z);
                    int bottomIndex = index + verticesPerLayer;

                    Vector3 localTopPosition = transform.InverseTransformPoint(topPosition);
                    Vector3 localBottomPosition = transform.InverseTransformPoint(bottomPosition);
                    _vertices[index] = localTopPosition;
                    _vertices[bottomIndex] = localBottomPosition;
                    _normals[index] = transform.InverseTransformDirection(_normalData[index]).normalized;
                    _normals[bottomIndex] = transform.InverseTransformDirection(-_normalData[index]).normalized;
                    Vector2 uv = new(x / (float)resolution, z / (float)resolution);
                    _uvs[index] = uv;
                    _uvs[bottomIndex] = uv;

                    minBounds = Vector3.Min(minBounds, Vector3.Min(localTopPosition, localBottomPosition));
                    maxBounds = Vector3.Max(maxBounds, Vector3.Max(localTopPosition, localBottomPosition));
                }

                if (z < resolution)
                {
                    for (int x = 0; x < resolution; x++)
                    {
                        int a = z * rowSize + x;
                        int b = a + 1;
                        int c = a + rowSize;
                        int d = c + 1;
                        int a2 = a + verticesPerLayer;
                        int b2 = b + verticesPerLayer;
                        int d2 = d + verticesPerLayer;
                        int triangleIndex = (z * resolution + x) * 12;

                        _triangles[triangleIndex] = a;
                        _triangles[triangleIndex + 1] = d;
                        _triangles[triangleIndex + 2] = b;
                        _triangles[triangleIndex + 3] = a;
                        _triangles[triangleIndex + 4] = c;
                        _triangles[triangleIndex + 5] = d;
                        _triangles[triangleIndex + 6] = b2;
                        _triangles[triangleIndex + 7] = d2;
                        _triangles[triangleIndex + 8] = a2;
                        _triangles[triangleIndex + 9] = d2;
                        _triangles[triangleIndex + 10] = c + verticesPerLayer;
                        _triangles[triangleIndex + 11] = a2;
                    }
                }

                if ((z + 1) % rowsPerFrame == 0)
                {
                    yield return null;
                }
            }

            _mesh.Clear(false);
            _mesh.SetVertices(_vertices);
            _mesh.SetNormals(_normals);
            _mesh.SetUVs(0, _uvs);
            _mesh.SetTriangles(_triangles, 0, false);
            _mesh.RecalculateTangents();

            Bounds bounds = new((minBounds + maxBounds) * 0.5f, maxBounds - minBounds);
            float maxDisplacement = _footStepDepth + _ridgeHeight;
            bounds.Expand(maxDisplacement * 2f);
            _mesh.bounds = bounds;
        }

        private bool TrySampleSurface(Vector3 worldPosition, Terrain[] terrains, out float height, out Vector3 normal)
        {
            foreach (Terrain terrain in terrains)
            {
                if (terrain == null || terrain.terrainData == null) continue;

                Vector3 local = terrain.transform.InverseTransformPoint(worldPosition);
                Vector3 size = terrain.terrainData.size;

                if (local.x < 0f || local.z < 0f || local.x > size.x || local.z > size.z)
                {
                    continue;
                }

                float u = Mathf.Clamp01(local.x / size.x);
                float v = Mathf.Clamp01(local.z / size.z);

                height = terrain.SampleHeight(worldPosition) + terrain.transform.position.y;
                normal = terrain.transform.TransformDirection(terrain.terrainData.GetInterpolatedNormal(u, v)).normalized;

                return true;
            }

            int mask = _groundMask.value != 0 ? _groundMask.value : Physics.DefaultRaycastLayers;

            Vector3 rayOrigin = new Vector3(worldPosition.x, 10000f, worldPosition.z);

            if (Physics.Raycast(rayOrigin, Vector3.down, out RaycastHit hit, 20000f, mask, QueryTriggerInteraction.Ignore))
            {
                height = hit.point.y;
                normal = hit.normal.normalized;
                return true;
            }

            height = transform.position.y;
            normal = Vector3.up;
            return false;
        }

        private IEnumerator CreateRenderTextures(int RT_HAndW)
        {
            RT_HAndW = Mathf.Max(64, RT_HAndW);

            if (_buffers != null && _buffers.Length == 2 &&
                _buffers[0] != null && _buffers[1] != null &&
                _buffers[0].width == RT_HAndW && _buffers[0].height == RT_HAndW &&
                _buffers[0].depth > 0 && _buffers[1].depth > 0 &&
                _buffers[0].IsCreated() && _buffers[1].IsCreated())
                yield break;

            ReleaseRenderTextures();
            _buffers = new RenderTexture[2];

            // These textures are camera destinations, including when URP uses RenderGraph.
            RenderTextureDescriptor descriptor = new(RT_HAndW, RT_HAndW, RenderTextureFormat.ARGB32, 24)
            {
                depthBufferBits = 24,
                msaaSamples = 1,
                useMipMap = false,
                autoGenerateMips = false,
                sRGB = false
            };

            for (int i = 0; i < _buffers.Length; i++)
            {
                _buffers[i] = new RenderTexture(descriptor)
                {
                    name = $"TrackRT_{i}",
                    filterMode = FilterMode.Bilinear,
                    wrapMode = TextureWrapMode.Clamp
                };

                _buffers[i].Create();
                yield return null;
            }
        }

        private IEnumerator ClearRenderTextures()
        {
            if (_buffers == null) yield break;

            RenderTexture previous = RenderTexture.active;
            try
            {
                foreach (RenderTexture buffer in _buffers)
                {
                    RenderTexture.active = buffer;
                    GL.Clear(false, true, Color.clear);
                    RenderTexture.active = previous;
                    yield return null;
                }
            }
            finally
            {
                RenderTexture.active = previous;
            }

            _readIndex = 0;
        }

        private void ReleaseRenderTextures()
        {
            if (_buffers == null) return;

            foreach (RenderTexture buffer in _buffers)
            {
                if (buffer == null) continue;
                buffer.Release();
                Destroy(buffer);
            }

            _buffers = null;
        }

        public void AddFootTrack(Vector3 worldPosition, Vector3 forward, Vector3 surfaceNormal, float width, float length, float strength, Shader brushShader)
        {
            if (!_isInitialized || _buffers == null || _surfaceMaterial == null || CameraManager.Instance == null)
                return;
            if ((_lastPosition - worldPosition).sqrMagnitude <= 0.16f) return;

            Vector3 localPosition = transform.InverseTransformPoint(worldPosition);
            Vector2 uv = new(localPosition.x / _patchSize, localPosition.z / _patchSize);

            if (uv.x < -0.05f || uv.x > 1.05f || uv.y < -0.05f || uv.y > 1.05f)
                return;

            Vector3 normal = surfaceNormal.sqrMagnitude > 0.001f ? surfaceNormal.normalized : Vector3.up;

            Vector3 projectedForward = Vector3.ProjectOnPlane(forward, normal);
            if (projectedForward.sqrMagnitude < 0.001f) projectedForward = transform.forward;
            projectedForward.Normalize();

            int writeIndex = 1 - _readIndex;

            if (CameraManager.Instance.DrawSnowTrack(_buffers[_readIndex], _buffers[writeIndex], brushShader, transform, _patchSize, width, length, worldPosition, projectedForward))
            {
                _readIndex = writeIndex;
                BindCurrentTexture();
                _lastPosition = worldPosition;
            }
        }

        private void BindCurrentTexture()
        {
            if (_surfaceMaterial == null || _buffers == null)
                return;
            SnowSurfaceController.SetTrackRT(_surfaceMaterial, _buffers[_readIndex]);
        }

        private void OnDestroy()
        {
            ReleaseRenderTextures();

            if (_mesh != null)
                Destroy(_mesh);
            if (_surfaceMaterial != null)
                Destroy(_surfaceMaterial);
        }
    }
}
