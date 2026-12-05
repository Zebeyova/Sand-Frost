using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace Base
{
    public sealed class RTCamera
    {
        private const string BrushShaderName = "Zebeyova/SandFootprintBrush";

        private readonly GameObject _gameObject;
        private readonly Camera _camera;
        private readonly Transform _brush;
        private readonly MeshRenderer _brushRenderer;
        private readonly Material _brushMaterial;

        public GameObject GameObject => _gameObject;
        public Camera Camera => _camera;

        public RTCamera(string cameraName, Transform parent, Material brushMaterial, int brushLayer)
        {
            _gameObject = new GameObject("RT_" + cameraName);
            _gameObject.transform.SetParent(parent, false);

            _camera = _gameObject.AddComponent<Camera>();
            _camera.enabled = false;
            _camera.orthographic = true;
            _camera.aspect = 1f;
            _camera.clearFlags = CameraClearFlags.Nothing;
            _camera.depthTextureMode = DepthTextureMode.None;
            _camera.allowHDR = false;
            _camera.allowMSAA = false;
            _camera.useOcclusionCulling = false;
            _camera.nearClipPlane = 0.01f;
            _camera.farClipPlane = 2f;
            _camera.cullingMask = 1 << brushLayer;

            GameObject brushObject = GameObject.CreatePrimitive(PrimitiveType.Quad);
            brushObject.name = "FootprintBrush";
            brushObject.layer = brushLayer;
            brushObject.transform.SetParent(_gameObject.transform, false);
            brushObject.transform.localPosition = new Vector3(0f, 0f, 1f);

            Collider collider = brushObject.GetComponent<Collider>();
            if (collider != null) Object.Destroy(collider);

            _brush = brushObject.transform;
            _brushRenderer = brushObject.GetComponent<MeshRenderer>();
            _brushRenderer.shadowCastingMode = ShadowCastingMode.Off;
            _brushRenderer.receiveShadows = false;
            _brushRenderer.enabled = false;

            if (brushMaterial != null)
            {
                _brushMaterial = new Material(brushMaterial);
            }
            else
            {
                Shader shader = Shader.Find(BrushShaderName);
                if (shader != null) _brushMaterial = new Material(shader);
            }

            if (_brushMaterial == null) Debug.LogError($"[RTCamera] 找不到脚印笔刷 Shader: {BrushShaderName}");
            else
            {
                _brushMaterial.name = "SandFootprintBrush_Runtime";
                _brushRenderer.sharedMaterial = _brushMaterial;
            }
        }

        public bool DrawBrush(RenderTexture target, Material surface, Transform patchTransform, float patchSize, Vector3 footprintWorldPosition, Vector3 footprintWorldForward, float width, float length, float strength, float ridgeStrength)
        {
            if (target == null || patchTransform == null || _brushMaterial == null || patchSize <= 0f) return false;

            Vector3 localPosition = patchTransform.InverseTransformPoint(footprintWorldPosition);
            Vector3 localForward = patchTransform.InverseTransformDirection(footprintWorldForward);
            localForward.y = 0f;
            if (localForward.sqrMagnitude < 0.0001f) localForward = Vector3.forward;
            localForward.Normalize();

            float halfSize = patchSize * 0.5f;
            Vector3 patchCenter = patchTransform.TransformPoint(new Vector3(halfSize, 0f, halfSize));
            float surfaceHeight = Vector3.Dot(footprintWorldPosition - patchCenter, patchTransform.up);
            _gameObject.transform.SetPositionAndRotation(
                patchCenter + patchTransform.up * (surfaceHeight + 1f),
                Quaternion.LookRotation(-patchTransform.up, patchTransform.forward));

            _camera.orthographicSize = halfSize;
            _brush.localPosition = new Vector3(localPosition.x - halfSize, localPosition.z - halfSize, 1f);
            _brush.localRotation = Quaternion.Euler(0f, 0f, -Mathf.Atan2(localForward.x, localForward.z) * Mathf.Rad2Deg);
            _brush.localScale = new Vector3(
                Mathf.Max(0.01f, width), Mathf.Max(0.01f, length), 1f);

            _brushMaterial.SetFloat("_Strength", Mathf.Clamp01(strength));
            _brushMaterial.SetFloat("_RidgeStrength", Mathf.Clamp01(ridgeStrength));

            try
            {
                _brushRenderer.enabled = true;
                var request = new UniversalRenderPipeline.SingleCameraRequest
                {
                    destination = target
                };
                RenderPipeline.SubmitRenderRequest(_camera, request);
                if (surface != null) surface.SetTexture("_FootStepTex", target);
                return true;
            }
            finally
            {
                _brushRenderer.enabled = false;
            }
        }

        public void Dispose()
        {
            if (_brushMaterial != null) Object.Destroy(_brushMaterial);
            if (_gameObject != null) Object.Destroy(_gameObject);
        }
    }

    public class CameraManager : MonoBehaviour
    {
        [Header("Sand Footprint Brush")]
        public Material footprintBrushMaterial;
        [Range(0, 31)] public int footprintBrushLayer = 7;

        private RTCamera _rtCamera;

        public static CameraManager Instance { get; private set; }

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
            CreateRTCamera();
        }

        private void CreateRTCamera()
        {
            if (_rtCamera != null) return;
            _rtCamera = new RTCamera("SandCamera", transform, footprintBrushMaterial, footprintBrushLayer);
        }

        public bool DrawFootprint(RenderTexture target, Material surface, Transform patchTransform, float patchSize, Vector3 worldPosition, Vector3 worldForward, float width, float length, float strength, float ridgeStrength)
        {
            CreateRTCamera();
            return _rtCamera != null && _rtCamera.DrawBrush(target, surface, patchTransform, patchSize, worldPosition, worldForward, width, length, strength, ridgeStrength);
        }

        private void OnDestroy()
        {
            _rtCamera?.Dispose();
            _rtCamera = null;
            if (Instance == this) Instance = null;
        }
    }
}
