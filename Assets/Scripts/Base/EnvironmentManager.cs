using Unity.Cinemachine;
using UnityEngine;
using System.Collections;
using Character;
using Assets.Scripts.TrackSystem;
using WorldStreamer2;

namespace Base
{
    [ExecuteInEditMode]
    public class EnvironmentManager : MonoBehaviour
    {
        [Header("Player Spawn")]
        public Transform playerSpawnPoint;
        public bool waitForSpawnGround = true;
        public LayerMask spawnGroundLayers = 1;
        [Min(1f)] public float spawnGroundProbeHeight = 2000f;
        [Min(0.01f)] public float spawnGroundClearance = 0.1f;
        public Light directionalLight;

        public Gradient sunColorGradient;
        public Gradient fogColorGradient;
        public Gradient cloudColorGradient;
        public Gradient scatteringColorGradient;
        public Gradient ambientColorGradient;

        [Header("Color Gradients Enable Flags")]
        public bool overrideSunColor = true;
        public bool overrideFogColor = true;
        public bool overrideCloudColor = true;
        public bool overrideAmbientColor = true;

        [Header("Base Wind")]
        [Range(0f, 5f)]
        public float baseWindPower = 3f;
        public float baseWindSpeed = 1f;

        [Header("Wind Burst")]
        [Range(0f, 10f)]
        public float burstsPower = 0.5f;
        public float burstsSpeed = 5f;
        public float burstsScale = 10f;

        [Header("Micro Wind")]
        [Range(0f, 1f)]
        public float microPower = 0.1f;
        public float microSpeed = 1f;
        public float microFrequency = 3f;

        [Space(10)] public float renderDistance = 30f;

        [Space(10)] public float Altitude = 1000f;
        public float volumeSize = 500f;
        public int volumeSamples = 25;

        private float _volumeOffset;
        private Mesh _quadMesh;
        private Matrix4x4[] _matrices;

        [Space(10)]
        public Material cloudsMaterial;
        private bool _hasIssuedMaterialWarning;

        private Camera _mainCam;
        private GameObject _player;
        private bool _disabledMainCam;
        private GameObject _loadingTarget;
        private Streamer[] _streamers;
        private bool _playerSpawnReady;

        void Awake()
        {
            _quadMesh = Resources.GetBuiltinResource<Mesh>("Quad.fbx");
            _matrices = new Matrix4x4[volumeSamples];
            _mainCam = Camera.main;
        }

        private void Start()
        {
            if (!Application.isPlaying) return;
            StartCoroutine(LoadWorld());
        }

        private IEnumerator LoadWorld()
        {
            _playerSpawnReady = !waitForSpawnGround;
            Vector3 spawnPosition = playerSpawnPoint != null ? playerSpawnPoint.position : Vector3.zero;
            _loadingTarget = new GameObject("SceneLoadingTarget");
            _loadingTarget.transform.position = spawnPosition;
            _streamers = FindObjectsByType<Streamer>(FindObjectsSortMode.None);
            foreach (Streamer streamer in _streamers)
                streamer.player = _loadingTarget.transform;

            yield return null;
            foreach (Streamer streamer in _streamers)
                if (streamer.streamerActive && streamer.sceneCollectionManagers != null &&
                    streamer.sceneCollectionManagers.Count > 0) streamer.CheckPositionTiles();

            float warningTime = Time.realtimeSinceStartup + 30f;
            bool warned = false;
            while (!AreWorldScenesReady(_streamers))
            {
                if (!warned && Time.realtimeSinceStartup >= warningTime)
                {
                    Debug.LogWarning("[WorldManager] 仍在等待场景分块加载和定位，尚未创建沙地 Mesh 和角色。", this);
                    warned = true;
                }
                yield return null;
            }

            Physics.SyncTransforms();
            PatchManager sand = PatchManager.Instance;
            if (sand != null)
            {
                if (!sand.isActiveAndEnabled || !sand.IsConfigured)
                {
                    Debug.LogError("[WorldManager] 沙地管理器未启用或 Mesh 配置不完整，停止创建角色。", this);
                    yield break;
                }

                sand.SetPlayer(_loadingTarget.transform);
                yield return sand.PreloadAround(_loadingTarget.transform.position);
                if (!sand.IsReadyForFootprints)
                {
                    Debug.LogError("[WorldManager] 沙地 Mesh 预加载未完成，停止创建角色。", this);
                    yield break;
                }
            }

            if (_mainCam != null)
            {
                _disabledMainCam = _mainCam.gameObject.activeSelf;
                _mainCam.gameObject.SetActive(false);
            }

            bool isFinished = CreatePlayer();
            if (!isFinished)
            {
                CleanupRuntimePlayer();
                Debug.LogError("[WorldManager] 玩家初始化失败");
                yield break;
            }

            foreach (Streamer streamer in _streamers)
                if (streamer != null) streamer.player = _player.transform;
            if (sand != null) sand.SetPlayer(_player.transform);
            Destroy(_loadingTarget);
            _loadingTarget = null;

            while (!_playerSpawnReady && _player != null)
                yield return null;

            GlobalMessage.Instance.Publish(new GetGameObject(_player));
            GlobalMessage.Instance.Publish(new EnvironmentReadyMessage(_player));
        }

        private static bool AreWorldScenesReady(Streamer[] streamers)
        {
            foreach (Streamer streamer in streamers)
            {
                if (streamer == null || !streamer.isActiveAndEnabled || !streamer.streamerActive ||
                    streamer.sceneCollectionManagers == null || streamer.sceneCollectionManagers.Count == 0) continue;

                if (!streamer.initialized || streamer.LoadingProgress < 1f) return false;

                foreach (SceneCollectionManager collection in streamer.sceneCollectionManagers)
                {
                    if (collection == null || !collection.active) continue;
                    if (collection.currentlySceneLoading > 0) return false;

                    foreach (SceneSplit split in collection.loadedScenes)
                        if (!split.loadingFinished || split.sceneGo == null ||
                            !split.scene.IsValid() || !split.scene.isLoaded) return false;
                }
            }

            StreamerLoadingManager loading = Streamer.loadingManager;
            return loading == null || (loading.ScenesToLoadCount == 0 && loading.AsyncOperationsCount == 0);
        }

        private bool CreatePlayer()
        {
            Vector3 spawnPosition = playerSpawnPoint != null ? playerSpawnPoint.position : Vector3.zero;
            Quaternion spawnRotation = playerSpawnPoint != null
                ? Quaternion.Euler(0f, playerSpawnPoint.eulerAngles.y, 0f)
                : Quaternion.identity;
            GameObject player = _player = PrefabManager.Instantiate(
                PrefabManager.Player_Unpack, spawnPosition, spawnRotation);
            if (player == null) return false;

            ThirdPersonController movement = player.GetComponentInChildren<ThirdPersonController>();
            CharacterController controller = movement != null ? movement.GetComponent<CharacterController>() : null;
            if (movement == null || controller == null) return false;

            bool movementWasEnabled = movement.enabled;
            bool controllerWasEnabled = controller.enabled;
            if (waitForSpawnGround)
            {
                movement.enabled = false;
                controller.enabled = false;
            }

            Transform followTarget = FindCameraTarget(player.transform);
            if (followTarget == null) return false;

            var virtualCamera = player.GetComponentInChildren<CinemachineVirtualCameraBase>(true);
            if (virtualCamera == null) return false;

            virtualCamera.Follow = followTarget;
            virtualCamera.LookAt = followTarget;

            if (waitForSpawnGround)
                StartCoroutine(WaitForSpawnGround(movement, controller, movementWasEnabled, controllerWasEnabled));

            return true;
        }

        private IEnumerator WaitForSpawnGround(ThirdPersonController movement, CharacterController controller,
            bool movementWasEnabled, bool controllerWasEnabled)
        {
            float warningTime = Time.realtimeSinceStartup + 30f;
            bool warned = false;
            var pollDelay = new WaitForSecondsRealtime(0.1f);

            while (_player != null && movement != null && controller != null)
            {
                float probeHeight = Mathf.Max(1f, spawnGroundProbeHeight);
                Vector3 origin = controller.transform.position + Vector3.up * probeHeight;
                if (Physics.Raycast(origin, Vector3.down, out RaycastHit hit, probeHeight * 2f,
                        spawnGroundLayers, QueryTriggerInteraction.Ignore) &&
                    !hit.transform.IsChildOf(_player.transform))
                {
                    float feetY =
                    controller.transform.TransformPoint(controller.center).y - controller.height * Mathf.Abs(controller.transform.lossyScale.y) * 0.5f;
                    _player.transform.position += Vector3.up * (hit.point.y + Mathf.Max(0.01f, spawnGroundClearance) - feetY);

                    Physics.SyncTransforms();
                    controller.enabled = controllerWasEnabled;
                    movement.enabled = movementWasEnabled;
                    _playerSpawnReady = true;
                    yield break;
                }

                if (!warned && Time.realtimeSinceStartup >= warningTime)
                {
                    Debug.LogWarning("[WorldManager] 出生点地面仍未就绪，角色保持暂停。请检查出生点、地形碰撞、Spawn Ground Layers，以及 Streamer 的 Spawned Player / Player Tag 设置。", this);
                    warned = true;
                }

                yield return pollDelay;
            }
        }

        private void OnDestroy()
        {
            if (Application.isPlaying) CleanupRuntimePlayer();
        }

        private void CleanupRuntimePlayer()
        {
            StopAllCoroutines();
            PrefabManager.Destroy(_player);
            PrefabManager.Destroy(_loadingTarget);
            _player = null;
            _loadingTarget = null;
            if (_disabledMainCam && _mainCam != null)
                _mainCam.gameObject.SetActive(true);
            _disabledMainCam = false;
        }

        private static Transform FindCameraTarget(Transform root)
        {
            foreach (Transform child in root.GetComponentsInChildren<Transform>(true))
                if (child.CompareTag("CinemachineTarget")) return child;
            return null;
        }

        void Update()
        {
            UpdateEnvironment();
            UpdateCloudsVolume();
            UpdateLighting();
        }

        private void UpdateEnvironment()
        {
            Shader.SetGlobalFloat("WindPower", baseWindPower);
            Shader.SetGlobalFloat("WindSpeed", baseWindSpeed);
            Shader.SetGlobalFloat("WindBurstsPower", burstsPower);
            Shader.SetGlobalFloat("WindBurstsSpeed", burstsSpeed);
            Shader.SetGlobalFloat("WindBurstsScale", burstsScale);
            Shader.SetGlobalFloat("MicroPower", microPower);
            Shader.SetGlobalFloat("MicroSpeed", microSpeed);
            Shader.SetGlobalFloat("MicroFrequency", microFrequency);
            Shader.SetGlobalFloat("GrassRenderDist", renderDistance);
        }

        private void UpdateCloudsVolume()
        {
            volumeSamples = Mathf.Max(1, volumeSamples);
            volumeSize = Mathf.Max(0, volumeSize);

            if (!cloudsMaterial) return;
            if (_matrices.Length != volumeSamples)
            {
                _matrices = new Matrix4x4[volumeSamples];
            }

            if (!cloudsMaterial.HasProperty("_ScatteringColor"))
            {
                if (_hasIssuedMaterialWarning) return;

                _hasIssuedMaterialWarning = true;
                return;
            }
            _hasIssuedMaterialWarning = false;

            BKCloudsController.SetCloudsPosition(cloudsMaterial, Altitude);
            BKCloudsController.SetCloudsHeight(cloudsMaterial, volumeSize);

            _volumeOffset = volumeSize / volumeSamples / 2f;
            Vector3 cloudsStartPosition = new Vector3(0, Altitude, 0) + (Vector3.up * (_volumeOffset * volumeSamples / 2f));

            for (int i = 0; i < volumeSamples; i++)
                _matrices[i] = Matrix4x4.TRS(cloudsStartPosition - (Vector3.up * (_volumeOffset * i)),
                    Quaternion.Euler(-90, 0, 0), new Vector3(10000, 10000, 10000));

            Graphics.DrawMeshInstanced(_quadMesh, 0, cloudsMaterial, _matrices, volumeSamples);
        }

        private void UpdateLighting()
        {
            if (!directionalLight) return;

            float dot = Vector3.Dot(directionalLight.transform.forward, Vector3.up);
            float time = (dot + 1f) / 2f;

            if (overrideFogColor)
                RenderSettings.fogColor = fogColorGradient.Evaluate(time);
            if (overrideSunColor)
                directionalLight.color = sunColorGradient.Evaluate(time);
            if (overrideAmbientColor)
                RenderSettings.ambientLight = ambientColorGradient.Evaluate(time);

            if (cloudsMaterial && cloudsMaterial.HasProperty("_ScatteringColor") && overrideCloudColor)
                BKCloudsController.SetScatteringColor(cloudsMaterial, scatteringColorGradient.Evaluate(time));
            else if (!cloudsMaterial)
                print("cloudsMaterial is null. Please assign a material.");
        }
    }
}
