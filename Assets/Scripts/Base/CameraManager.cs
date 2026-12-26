using UnityEngine;

namespace Base
{
    public class CameraManager : MonoBehaviour
    {
        public static CameraManager Instance { get; private set; }

        private Material _brush;
        private Material _sourceBrush;

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
        }

        public bool DrawSnowTrack(RenderTexture history, RenderTexture target, Material brushMaterial, Transform patchTransform, float patchSize,
            Vector3 start, Vector3 end, float width, float strength, float ridgeStrength, float edgeSoftness)
        {
            if (history == null || target == null || history == target || brushMaterial == null ||
                patchTransform == null || patchSize <= 0f || width <= 0f || strength <= 0f)
                return false;

            if (_brush == null || _sourceBrush != brushMaterial)
            {
                if (_brush != null) Destroy(_brush);
                _sourceBrush = brushMaterial;
                _brush = new Material(brushMaterial) { name = "TrackBrush_Runtime" };
            }

            // Measure the footprint in metres along the patch axes, including non-uniform scale.
            Vector3 scale = patchTransform.lossyScale;
            Vector3 a = Vector3.Scale(patchTransform.InverseTransformPoint(start), scale);
            Vector3 b = Vector3.Scale(patchTransform.InverseTransformPoint(end), scale);
            TrackBrushController.SetSegment_Ends(_brush, new Vector4(a.x, a.z, b.x, b.z));
            TrackBrushController.SetPatch_Size(_brush, new Vector4(patchSize * scale.x, patchSize * scale.z, 0f, 0f));
            TrackBrushController.SetTrack_Radius(_brush, Mathf.Max(0.005f, width * 0.5f));
            TrackBrushController.SetDepression_Strength(_brush, Mathf.Clamp01(strength));
            TrackBrushController.SetRidge_Strength(_brush, Mathf.Clamp01(ridgeStrength));
            TrackBrushController.SetEdge_Softness(_brush, Mathf.Clamp(edgeSoftness, 0.01f, 0.5f));

            RenderTexture previous = RenderTexture.active;
            try
            {
                Graphics.Blit(history, target, _brush, 0);
                return true;
            }
            finally
            {
                RenderTexture.active = previous;
            }
        }

        private void OnDestroy()
        {
            if (_brush != null) Destroy(_brush);
            if (Instance == this) Instance = null;
        }
    }
}
