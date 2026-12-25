using UnityEngine;

namespace Assets.Scripts.TrackSystem
{
    public class TrackPrint : MonoBehaviour
    {
        [Header("Ground Detection")]
        [Tooltip("Optional point at the character's base. Otherwise uses the CharacterController bottom.")]
        public Transform groundProbe;
        public LayerMask layer;
        [Min(0.01f)] public float raycastHeight = 0.25f;
        [Min(0.01f)] public float raycastDistance = 0.7f;
        [Min(0f)] public float groundContactTolerance = 0.12f;

        [Header("Continuous Track")]
        [Min(0.01f)] public float trackWidth = 0.5f;
        [Min(0.001f)] public float minSegmentDistance = 0.05f;
        [Min(0f)] public float minDrawInterval = 0.04f;
        [Tooltip("A larger movement between samples starts a new track instead of bridging a teleport.")]
        [Min(0.1f)] public float maxSegmentLength = 2f;
        [Range(0f, 1f)] public float strength = 1f;

        private Character.ThirdPersonController _movement;
        private CharacterController _controller;
        private Vector3 _lastGroundPoint;
        private bool _hasGroundPoint;
        private float _lastDrawTime;

        private void Awake()
        {
            _movement = GetComponentInParent<Character.ThirdPersonController>();
            _controller = GetComponentInParent<CharacterController>();
        }

        private void OnDisable()
        {
            _hasGroundPoint = false;
        }

        // Sample after the movement controller has updated its position and grounded state.
        private void LateUpdate()
        {
            PatchManager manager = PatchManager.Instance;
            if (manager == null || !manager.isActiveAndEnabled || !manager.IsConfigured || strength <= 0f)
            {
                _hasGroundPoint = false;
                return;
            }

            manager.SetPlayer(_controller != null ? _controller.transform : transform);
            if (!TryGetGroundPoint(out Vector3 point))
            {
                _hasGroundPoint = false;
                return;
            }

            if (_hasGroundPoint && (point - _lastGroundPoint).sqrMagnitude > maxSegmentLength * maxSegmentLength)
                _hasGroundPoint = false;

            Vector3 planarDelta = point - _lastGroundPoint;
            planarDelta.y = 0f;
            float spacing = Mathf.Min(Mathf.Max(0.001f, minSegmentDistance), Mathf.Max(0.01f, trackWidth) * 0.25f);
            if (_hasGroundPoint && (planarDelta.sqrMagnitude < spacing * spacing || Time.time - _lastDrawTime < minDrawInterval))
                return;

            Vector3 start = _hasGroundPoint ? _lastGroundPoint : point;
            if (!manager.AddTrackSegment(start, point, trackWidth, strength)) return;

            _lastGroundPoint = point;
            _hasGroundPoint = true;
            _lastDrawTime = Time.time;
        }

        private bool TryGetGroundPoint(out Vector3 point)
        {
            point = default;
            if (_movement != null && (!_movement.isActiveAndEnabled || !_movement.Grounded)) return false;
            if (_movement == null && _controller != null && (!_controller.enabled || !_controller.isGrounded)) return false;

            Vector3 basePosition = groundProbe != null ? groundProbe.position : transform.position;
            if (groundProbe == null && _controller != null && _controller.enabled)
            {
                Bounds bounds = _controller.bounds;
                basePosition = new Vector3(bounds.center.x, bounds.min.y, bounds.center.z);
            }

            float height = Mathf.Max(0.01f, raycastHeight);
            float contactDistance = height + Mathf.Max(0f, groundContactTolerance);
            int mask = layer.value != 0 ? layer.value : PatchManager.Instance.groundMask.value;
            if (mask == 0) mask = Physics.DefaultRaycastLayers;
            if (!Physics.Raycast(basePosition + Vector3.up * height, Vector3.down, out RaycastHit hit,
                    Mathf.Max(raycastDistance, contactDistance), mask, QueryTriggerInteraction.Ignore) || hit.distance > contactDistance)
                return false;

            point = hit.point;
            return true;
        }
    }
}
