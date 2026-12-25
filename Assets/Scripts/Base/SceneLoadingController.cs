using System.Collections;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace Base
{
    public sealed class SceneLoadingController : MonoBehaviour
    {
        [SerializeField] private string targetSceneName = "Scene_SandFrost";
        [SerializeField] private string loadingTitle = "SandFrost";

        private AsyncOperation _loadingOperation;
        private float _progress;
        private string _errorMessage;
        private bool _environmentReady;

        private void Awake()
        {
            DontDestroyOnLoad(gameObject);
            GlobalMessage.Instance.Subscribe<EnvironmentReadyMessage>(OnEnvironmentReady);
        }

        private void Start()
        {
            StartCoroutine(LoadTargetScene());
        }

        private IEnumerator LoadTargetScene()
        {
            if (string.IsNullOrWhiteSpace(targetSceneName))
            {
                _errorMessage = "Target scene is not configured.";
                yield break;
            }

            if (SceneManager.GetActiveScene().name == targetSceneName)
            {
                _progress = 1f;
                yield break;
            }

            _loadingOperation = SceneManager.LoadSceneAsync(targetSceneName, LoadSceneMode.Single);
            if (_loadingOperation == null)
            {
                _errorMessage = $"Unable to load scene: {targetSceneName}";
                yield break;
            }

            // Unity reports 0.9 while an async scene is ready but waiting for activation.
            _loadingOperation.allowSceneActivation = false;

            while (_loadingOperation.progress < 0.9f)
            {
                _progress = Mathf.Clamp01(_loadingOperation.progress / 0.9f) * 0.9f;
                yield return null;
            }

            _progress = 0.9f;
            yield return null;
            _loadingOperation.allowSceneActivation = true;

            while (!_loadingOperation.isDone)
            {
                _progress = Mathf.Lerp(0.9f, 0.95f, _loadingOperation.progress);
                yield return null;
            }

            // EnvironmentManager publishes this after terrain, sand mesh and
            // the player spawn position have all been initialized.
            while (!_environmentReady)
            {
                _progress = Mathf.MoveTowards(_progress, 0.99f, Time.unscaledDeltaTime * 0.05f);
                yield return null;
            }

            _progress = 1f;
            yield return null;
            Destroy(gameObject);
        }

        private void OnEnvironmentReady(EnvironmentReadyMessage message)
        {
            _environmentReady = message != null && message.Player != null;
        }

        private void OnDestroy()
        {
            GlobalMessage.Instance.Unsubscribe<EnvironmentReadyMessage>(OnEnvironmentReady);
        }

        private void OnGUI()
        {
            Color previousColor = GUI.color;
            GUI.color = new Color(0.035f, 0.045f, 0.06f, 1f);
            GUI.DrawTexture(new Rect(0f, 0f, Screen.width, Screen.height), Texture2D.whiteTexture);

            float scale = Mathf.Max(0.75f, Screen.height / 900f);
            float panelWidth = Mathf.Min(700f * scale, Screen.width - 80f);
            float panelHeight = 180f * scale;
            float panelX = (Screen.width - panelWidth) * 0.5f;
            float panelY = (Screen.height - panelHeight) * 0.5f;

            GUI.color = new Color(0.08f, 0.1f, 0.14f, 1f);
            GUI.Box(new Rect(panelX, panelY, panelWidth, panelHeight), GUIContent.none);

            GUIStyle titleStyle = new GUIStyle(GUI.skin.label)
            {
                alignment = TextAnchor.MiddleCenter,
                fontSize = Mathf.RoundToInt(30f * scale),
                fontStyle = FontStyle.Bold
            };
            GUI.color = Color.white;
            GUI.Label(new Rect(panelX, panelY + 18f * scale, panelWidth, 48f * scale), loadingTitle, titleStyle);

            float barWidth = panelWidth - 80f * scale;
            float barHeight = Mathf.Max(12f, 18f * scale);
            float barX = panelX + 40f * scale;
            float barY = panelY + 100f * scale;

            GUI.color = new Color(0.16f, 0.18f, 0.23f, 1f);
            GUI.Box(new Rect(barX, barY, barWidth, barHeight), GUIContent.none);
            GUI.color = new Color(0.95f, 0.55f, 0.2f, 1f);
            GUI.DrawTexture(new Rect(barX, barY, barWidth * _progress, barHeight), Texture2D.whiteTexture);

            GUIStyle messageStyle = new GUIStyle(GUI.skin.label)
            {
                alignment = TextAnchor.MiddleCenter,
                fontSize = Mathf.RoundToInt(16f * scale)
            };
            GUI.color = new Color(0.78f, 0.82f, 0.88f, 1f);
            string message = string.IsNullOrEmpty(_errorMessage)
                ? $"Loading... {Mathf.RoundToInt(_progress * 100f)}%"
                : _errorMessage;
            GUI.Label(new Rect(panelX, panelY + 125f * scale, panelWidth, 36f * scale), message, messageStyle);

            GUI.color = previousColor;
        }
    }
}
