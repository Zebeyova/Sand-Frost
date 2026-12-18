using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace Base
{
    public sealed class RTCamera
    {
        private readonly GameObject _obj;
        private readonly Camera _camera;
        private readonly Transform _brush;
        private readonly MeshRenderer _brushRenderer;
        private readonly Material _brushMaterial;
        private readonly int _historyMergePass = -1;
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

            GameObject brush = GameObject.CreatePrimitive(PrimitiveType.Quad);
            brush.name = "TrackBrush";
            brush.layer = brushLayer;
            brush.transform.SetParent(_obj.transform, false);
            brush.transform.localPosition = new Vector3(0f, 0f, 1f);

            if (brush.TryGetComponent<Collider>(out var collider))
                Object.Destroy(collider);

            _brush = brush.transform;
            _brushRenderer = brush.GetComponent<MeshRenderer>();
            _brushRenderer.shadowCastingMode = ShadowCastingMode.Off;
            _brushRenderer.receiveShadows = false;
            _brushRenderer.enabled = false;

            if (shader != null) _brushMaterial = new Material(shader);
            if (_brushMaterial != null)
            {
                _brushMaterial.name = "TrackBrush_Runtime";
                _brushRenderer.sharedMaterial = _brushMaterial;
                _historyMergePass = _brushMaterial.FindPass("AccumulateHistory");
                if (_historyMergePass < 0)
                    Debug.LogError("[RTCamera] 脚印 Shader 缺少 AccumulateHistory Pass");
            }
            else Debug.LogError($"[RTCamera] 找不到脚印 Shader");
        }

        public bool DrawRT(RenderTexture history, RenderTexture target, Transform patchTransform, float patchSize, float width, float length, Vector3 worldPosition, Vector3 worldForward)
        {
            if (history == null || target == null || history == target || patchTransform == null ||
                _camera == null || _brush == null || _brushMaterial == null || _historyMergePass < 0 || patchSize <= 0f)
                return false;

            Vector3 localPosition = patchTransform.InverseTransformPoint(worldPosition);
            Vector3 localForward = patchTransform.InverseTransformDirection(worldForward);
            localForward.y = 0f;
            if (localForward.sqrMagnitude < 0.0001f) localForward = Vector3.forward;
            else localForward.Normalize();

            float halfSize = patchSize * 0.5f;
            Vector3 patchCenter = patchTransform.TransformPoint(new Vector3(halfSize, 0f, halfSize));
            float surfaceHeight = Vector3.Dot(worldPosition - patchCenter, patchTransform.up);
            _obj.transform.SetPositionAndRotation(patchCenter + patchTransform.up * (surfaceHeight + 1f),
            Quaternion.LookRotation(-patchTransform.up, patchTransform.forward));

            _camera.orthographicSize = halfSize;
            _brush.SetLocalPositionAndRotation(new Vector3(localPosition.x - halfSize, localPosition.z - halfSize, 1f),
            Quaternion.Euler(0f, 0f, -Mathf.Atan2(localForward.x, localForward.z) * Mathf.Rad2Deg));
            _brush.localScale = new Vector3(Mathf.Max(0.01f, width), Mathf.Max(0.01f, length), 1f);

            RenderTexture previous = RenderTexture.active;
            _brushRenderer.enabled = true;

            try
            {
                var request = new UniversalRenderPipeline.SingleCameraRequest
                {
                    destination = target
                };
                RenderPipeline.SubmitRenderRequest(_camera, request);
                // URP may render through an intermediate color buffer. Merge history only
                // after the camera has finished writing the current footprint to target.
                Graphics.Blit(history, target, _brushMaterial, _historyMergePass);
                return true;
            }
            finally
            {
                _brushRenderer.enabled = false;
                RenderTexture.active = previous;
            }
        }
        public void Dispose()
        {
            if (_brushMaterial != null) Object.Destroy(_brushMaterial);
            if (_obj != null) Object.Destroy(_obj);
        }
    }
    public class CameraManager : MonoBehaviour
    {
        [Header("FootTrack Brush")]
        [Range(0, 31)] public int footprintBrushLayer = 7;
        private (GameObject, bool) whoInGrounded;
        private RTCamera _rtCamera;

        public static CameraManager Instance { get; private set; }

        private void OnEnable()
        {
            GlobalMessage.Instance.Subscribe<GetObjInGround>(OnPlayerInGrounded);
        }
        private void OnDisable()
        {
            GlobalMessage.Instance.Unsubscribe<GetObjInGround>(OnPlayerInGrounded);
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

        private void OnPlayerInGrounded(GetObjInGround message)
        {
            if (message.Obj.CompareTag("Player"))
            {
                whoInGrounded.Item1 = message.Obj;
                whoInGrounded.Item2 = message.InGround;
            }
        }

        private void CreateRTCamera(Shader brushShader)
        {
            if (_rtCamera != null || brushShader == null) return;
            _rtCamera = new RTCamera(transform, brushShader, footprintBrushLayer);
        }

        public bool DrawSnowTrack(RenderTexture history, RenderTexture target, Shader brushShader, Transform patchTransform, float patchSize, float width, float length, Vector3 worldPosition, Vector3 worldForward)
        {
            if (whoInGrounded.Item2 != true || target == null || brushShader == null)
                return false;

            CreateRTCamera(brushShader);
            return _rtCamera.DrawRT(history, target, patchTransform, patchSize, width, length, worldPosition, worldForward);
        }

        private void OnDestroy()
        {
            _rtCamera?.Dispose();
            _rtCamera = null;
            if (Instance == this) Instance = null;
        }
    }
}
