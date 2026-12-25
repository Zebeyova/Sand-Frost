using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace Base
{
    public sealed class RTCamera
    {
        private readonly GameObject _obj;
        private readonly Camera _camera;
        private readonly Transform _transform;
        private readonly MeshRenderer _renderer;
        private readonly Material _material;
        private readonly int _historyMergePass = -1;
        private readonly int _smoothHistoryPass = -1;
        public RTCamera(Transform parent, Shader shader, int brushLayer)
        {
            if (parent == null || shader == null) return;
            _obj = new("RT" + shader.name);
            _obj.transform.SetParent(parent, false);

            _camera = _obj.AddComponent<Camera>();
            _camera.enabled = false;
            _camera.orthographic = true;
            _camera.aspect = 1f;
            _camera.clearFlags = CameraClearFlags.SolidColor;
            _camera.backgroundColor = Color.clear;
            _camera.depthTextureMode = DepthTextureMode.None;
            _camera.allowHDR = false;
            _camera.allowMSAA = false;
            _camera.useOcclusionCulling = false;
            _camera.nearClipPlane = 0.01f;
            _camera.farClipPlane = 2f;
            _camera.cullingMask = 1 << brushLayer;

            UniversalAdditionalCameraData cameraData = _camera.GetUniversalAdditionalCameraData();
            cameraData.renderPostProcessing = false;
            cameraData.renderShadows = false;
            cameraData.requiresColorOption = CameraOverrideOption.Off;
            cameraData.requiresDepthOption = CameraOverrideOption.Off;

            GameObject brush = GameObject.CreatePrimitive(PrimitiveType.Quad);
            brush.name = "TrackBrush";
            brush.layer = brushLayer;
            brush.transform.SetParent(_obj.transform, false);
            brush.transform.localPosition = new Vector3(0f, 0f, 1f);

            if (brush.TryGetComponent<Collider>(out var collider))
                Object.Destroy(collider);

            _transform = brush.transform;
            _renderer = brush.GetComponent<MeshRenderer>();
            _renderer.shadowCastingMode = ShadowCastingMode.Off;
            _renderer.receiveShadows = false;
            _renderer.enabled = false;

            if (shader != null) _material = new Material(shader);
            if (_material != null)
            {
                _material.name = "TrackBrush_Runtime";
                _renderer.sharedMaterial = _material;
                _historyMergePass = _material.FindPass("AccumulateHistory");
                _smoothHistoryPass = _material.FindPass("SmoothHistory");
                if (_historyMergePass < 0)
                    Debug.LogError("[RTCamera] 脚印 Shader 缺少 AccumulateHistory Pass");
                if (_smoothHistoryPass < 0)
                    Debug.LogError("[RTCamera] 脚印 Shader 缺少 SmoothHistory Pass");
            }
            else Debug.LogError($"[RTCamera] 找不到脚印 Shader");
        }

        public bool DrawRT(RenderTexture history, RenderTexture target, Transform patchTransform, float patchSize,
            Vector3 start, Vector3 end, float width, float strength, float ridgeStrength, float edgeSoftness,
            float smoothing)
        {
            if (history == null || target == null || history == target || patchTransform == null ||
                _camera == null || _transform == null || _material == null || _historyMergePass < 0 ||
                _smoothHistoryPass < 0 || patchSize <= 0f)
                return false;

            float halfSize = patchSize * 0.5f;
            Vector3 patchCenter = patchTransform.TransformPoint(new Vector3(halfSize, 0f, halfSize));
            Vector3 right = patchTransform.right;
            Vector3 forward = patchTransform.forward;
            Vector2 a = new(Vector3.Dot(start - patchCenter, right), Vector3.Dot(start - patchCenter, forward));
            Vector2 b = new(Vector3.Dot(end - patchCenter, right), Vector3.Dot(end - patchCenter, forward));
            Vector2 direction = b - a;
            Vector2 center = (a + b) * 0.5f;
            float segmentLength = direction.magnitude;
            float radius = Mathf.Max(0.005f, width * 0.5f);
            float softness = Mathf.Clamp(edgeSoftness, 0.01f, 0.5f);
            float diameter = 2f * radius * (1f + softness);
            float brushLength = segmentLength + diameter;
            float surfaceHeight = Vector3.Dot((start + end) * 0.5f - patchCenter, patchTransform.up);
            _obj.transform.SetPositionAndRotation(patchCenter + patchTransform.up * (surfaceHeight + 1f),
                Quaternion.LookRotation(-patchTransform.up, forward));

            float worldWidth = patchTransform.TransformVector(Vector3.right * patchSize).magnitude;
            float worldHeight = patchTransform.TransformVector(Vector3.forward * patchSize).magnitude;
            _camera.orthographicSize = Mathf.Max(0.001f, worldHeight * 0.5f);
            _camera.aspect = worldWidth / Mathf.Max(0.001f, worldHeight);
            float angle = segmentLength > 0.0001f ? -Mathf.Atan2(direction.x, direction.y) * Mathf.Rad2Deg : 0f;
            _transform.SetLocalPositionAndRotation(new Vector3(center.x, center.y, 1f), Quaternion.Euler(0f, 0f, angle));
            _transform.localScale = new Vector3(diameter, brushLength, 1f);
            TrackBrushController.SetBrush_Size(_material, new Vector4(diameter, brushLength, 0f, 0f));
            TrackBrushController.SetSegment_Half_Length(_material, segmentLength * 0.5f);
            TrackBrushController.SetTrack_Radius(_material, radius);
            TrackBrushController.SetDepression_Strength(_material, Mathf.Clamp01(strength));
            TrackBrushController.SetRidge_Strength(_material, Mathf.Clamp01(ridgeStrength));
            TrackBrushController.SetEdge_Softness(_material, softness);
            TrackBrushController.SetSmoothing(_material, Mathf.Clamp01(smoothing));

            RenderTexture previous = RenderTexture.active;
            _renderer.enabled = true;

            try
            {
                var request = new UniversalRenderPipeline.SingleCameraRequest
                {
                    destination = target
                };
                RenderPipeline.SubmitRenderRequest(_camera, request);
                Graphics.Blit(history, target, _material, _historyMergePass);
                // The merged target is smoothed back into the history buffer.
                // This keeps one shared, stable RT for both surface materials.
                Graphics.Blit(target, history, _material, _smoothHistoryPass);
                return true;
            }
            finally
            {
                _renderer.enabled = false;
                RenderTexture.active = previous;
            }
        }
        public void Dispose()
        {
            if (_material != null) Object.Destroy(_material);
            if (_obj != null) Object.Destroy(_obj);
        }
    }
    public class CameraManager : MonoBehaviour
    {
        [Header("Track Brush")]
        [Range(0, 31)] public int footprintBrushLayer = 7;
        [Range(0f, 1f)] public float trackSmoothing = 0.35f;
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
        }

        private void CreateRTCamera(Shader brushShader)
        {
            if (_rtCamera != null || brushShader == null) return;
            _rtCamera = new RTCamera(transform, brushShader, footprintBrushLayer);
        }

        public bool DrawSnowTrack(RenderTexture history, RenderTexture target, Shader brushShader, Transform patchTransform, float patchSize,
            Vector3 start, Vector3 end, float width, float strength, float ridgeStrength, float edgeSoftness)
        {
            if (target == null || brushShader == null)
                return false;

            CreateRTCamera(brushShader);
            return _rtCamera.DrawRT(history, target, patchTransform, patchSize, start, end, width, strength,
                ridgeStrength, edgeSoftness, trackSmoothing);
        }

        private void OnDestroy()
        {
            _rtCamera?.Dispose();
            _rtCamera = null;
            if (Instance == this) Instance = null;
        }
    }
}
