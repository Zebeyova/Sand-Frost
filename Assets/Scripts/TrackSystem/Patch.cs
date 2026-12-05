using System.Collections.Generic;
using Base;
using UnityEngine;
using UnityEngine.Rendering;

namespace Assets.Scripts.TrackSystem
{
    [RequireComponent(typeof(MeshFilter), typeof(MeshRenderer))]
    public class Patch : MonoBehaviour
    {
        private const string FootStepTex = "_TrackRT";
        private const string FootStepDepth = "_FootStepDepth";
        private const string RidgeHeight = "_RidgeHeight";
        private const string PatchSize = "_PatchSize";
        private const string PatchCenter = "_PatchCenter";

        private float _patchSize;
        private float _surfaceOffset;
        private float _thickness;
        private float _footStepDepth;
        private float _ridgeHeight;
        private float _ridgeStrength;

        private LayerMask _groundMask;
        private Mesh _mesh;
        private MeshRenderer _meshRenderer;
        private Material _surfaceMaterial;
        private RenderTexture[] _buffers;
        private int _readIndex;
        private Vector3 _lastPosition;

        public void Initialize(Vector2Int coordinate, float patchSize, int meshResolution, int textureResolution, Shader surfaceShader, LayerMask groundMask, float surfaceOffset, float thickness, float depressionDepth, float ridgeHeight, float ridgeStrength)
        {
            _patchSize = patchSize;
            _groundMask = groundMask;
            _surfaceOffset = Mathf.Max(0f, surfaceOffset);
            _thickness = Mathf.Max(0f, thickness);
            _footStepDepth = Mathf.Max(0f, depressionDepth);
            _ridgeHeight = Mathf.Max(0f, ridgeHeight);
            _ridgeStrength = ridgeStrength;

            _meshRenderer = GetComponent<MeshRenderer>();
            _meshRenderer.shadowCastingMode = ShadowCastingMode.Off;
            _meshRenderer.receiveShadows = true;

            _mesh = new Mesh
            {
                name = $"SandPatchMesh_{coordinate.x}_{coordinate.y}",
                indexFormat = IndexFormat.UInt32
            };
            _mesh.MarkDynamic();

            MeshFilter meshFilter = GetComponent<MeshFilter>();
            meshFilter.sharedMesh = _mesh;

            _surfaceMaterial = new Material(surfaceShader)
            {
                name = $"SandSurface_{coordinate.x}_{coordinate.y}"
            };

            // 告诉 Shader 当前 patch 的尺寸和世界空间中心。
            if (_surfaceMaterial.HasProperty(PatchSize))
                _surfaceMaterial.SetFloat(PatchSize, _patchSize);

            Vector3 patchCenter = transform.TransformPoint(
                new Vector3(_patchSize * 0.5f, 0f, _patchSize * 0.5f));

            if (_surfaceMaterial.HasProperty(PatchCenter))
            {
                _surfaceMaterial.SetVector(
                    PatchCenter,
                    new Vector4(patchCenter.x, patchCenter.y, patchCenter.z, 0f));
            }

            BuildGridMesh(meshResolution);
            CreateRenderTextures(textureResolution);
            ClearRenderTextures();

            if (_surfaceMaterial.HasProperty(FootStepDepth))
                _surfaceMaterial.SetFloat(FootStepDepth, _footStepDepth);

            if (_surfaceMaterial.HasProperty(RidgeHeight))
                _surfaceMaterial.SetFloat(RidgeHeight, _ridgeHeight);

            _meshRenderer.sharedMaterial = _surfaceMaterial;
            BindCurrentTexture();
        }

        private void BuildGridMesh(int resolution)
        {
            resolution = Mathf.Max(2, resolution);

            int rowSize = resolution + 1;
            int verticesPerLayer = rowSize * rowSize;
            int vertexCount = verticesPerLayer * 2;

            List<Vector3> vertices = new List<Vector3>(vertexCount);
            List<Vector3> normals = new List<Vector3>(vertexCount);
            List<Vector2> uvs = new List<Vector2>(vertexCount);
            List<int> triangles = new List<int>(resolution * resolution * 12);

            Vector3[] heightData = new Vector3[verticesPerLayer];
            Vector3[] normalData = new Vector3[verticesPerLayer];

            for (int z = 0; z <= resolution; z++)
            {
                for (int x = 0; x <= resolution; x++)
                {
                    float u = x / (float)resolution;
                    float v = z / (float)resolution;

                    Vector3 localPosition = new(u * _patchSize, 0f, v * _patchSize);
                    Vector3 samplePosition = transform.TransformPoint(localPosition);
                    samplePosition.y = 10000f;

                    TrySampleSurface(samplePosition, out float surfaceHeight, out Vector3 surfaceNormal);

                    int index = z * rowSize + x;
                    heightData[index] = new Vector3(samplePosition.x, surfaceHeight, samplePosition.z);
                    normalData[index] = surfaceNormal.normalized;
                }
            }

            for (int layer = 0; layer < 2; layer++)
            {
                for (int i = 0; i < verticesPerLayer; i++)
                {
                    Vector3 sampledWorldPosition = heightData[i];

                    float yOffset = layer == 0
                        ? _surfaceOffset
                        : -_thickness;

                    Vector3 finalWorldPosition = new Vector3(
                        sampledWorldPosition.x,
                        sampledWorldPosition.y + yOffset,
                        sampledWorldPosition.z);

                    vertices.Add(transform.InverseTransformPoint(finalWorldPosition));

                    Vector3 normal = normalData[i];
                    if (layer == 1)
                        normal = -normal;

                    normals.Add(
                        transform.InverseTransformDirection(normal).normalized);

                    int x = i % rowSize;
                    int z = i / rowSize;

                    uvs.Add(new Vector2(
                        x / (float)resolution,
                        z / (float)resolution));
                }
            }

            for (int z = 0; z < resolution; z++)
            {
                for (int x = 0; x < resolution; x++)
                {
                    int a = z * rowSize + x;
                    int b = a + 1;
                    int c = a + rowSize;
                    int d = c + 1;

                    triangles.Add(a);
                    triangles.Add(d);
                    triangles.Add(b);

                    triangles.Add(a);
                    triangles.Add(c);
                    triangles.Add(d);

                    int a2 = a + verticesPerLayer;
                    int b2 = b + verticesPerLayer;
                    int c2 = c + verticesPerLayer;
                    int d2 = d + verticesPerLayer;

                    triangles.Add(b2);
                    triangles.Add(d2);
                    triangles.Add(a2);

                    triangles.Add(d2);
                    triangles.Add(c2);
                    triangles.Add(a2);
                }
            }

            _mesh.Clear(false);
            _mesh.SetVertices(vertices);
            _mesh.SetNormals(normals);
            _mesh.SetUVs(0, uvs);
            _mesh.SetTriangles(triangles, 0, false);
            _mesh.RecalculateBounds();

            Bounds bounds = _mesh.bounds;
            float maxDisplacement = _footStepDepth + _ridgeHeight;
            bounds.Expand(maxDisplacement * 2f);
            _mesh.bounds = bounds;
        }

        private bool TrySampleSurface(Vector3 worldPosition, out float height, out Vector3 normal)
        {
            Terrain[] terrains = Terrain.activeTerrains;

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

        private void CreateRenderTextures(int RT_HAndW)
        {
            RT_HAndW = Mathf.Max(64, RT_HAndW);
            _buffers = new RenderTexture[2];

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
            }
        }

        private void ClearRenderTextures()
        {
            if (_buffers == null) return;

            RenderTexture previous = RenderTexture.active;

            foreach (RenderTexture buffer in _buffers)
            {
                RenderTexture.active = buffer;
                GL.Clear(true, true, Color.clear);
            }

            RenderTexture.active = previous;
            _readIndex = 0;
        }

        public void AddFootTrack(Vector3 worldPosition, Vector3 forward, Vector3 surfaceNormal, float width, float length, float strength)
        {
            if (_buffers == null || _surfaceMaterial == null || CameraManager.Instance == null)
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
            Graphics.Blit(_buffers[_readIndex], _buffers[writeIndex]);

            if (CameraManager.Instance.DrawFootprint(_buffers[writeIndex], _surfaceMaterial, transform, _patchSize, worldPosition, projectedForward, width, length, strength, _ridgeStrength))
                _readIndex = writeIndex;
        }

        private void BindCurrentTexture()
        {
            if (_surfaceMaterial == null || _buffers == null)
                return;
            _surfaceMaterial.SetTexture(FootStepTex, _buffers[_readIndex]);
        }

        private void OnDestroy()
        {
            if (_buffers != null)
            {
                foreach (RenderTexture buffer in _buffers)
                {
                    if (buffer == null) continue;

                    buffer.Release();
                    Destroy(buffer);
                }
            }

            if (_mesh != null)
                Destroy(_mesh);
            if (_surfaceMaterial != null)
                Destroy(_surfaceMaterial);
        }
    }
}