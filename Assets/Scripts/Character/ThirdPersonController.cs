using Base;
using UnityEngine;
using UnityEngine.InputSystem;

namespace Character
{
    [RequireComponent(typeof(CharacterController))]
    [RequireComponent(typeof(PlayerInputs))]
#if ENABLE_INPUT_SYSTEM
    [RequireComponent(typeof(PlayerInput))]
#endif
    public class ThirdPersonController : MonoBehaviour
    {
        public enum CharacterState
        {
            Idle,
            Walk,
            Run,
            Jump,
            Fall
        }

        private const float _threshold = 0.01f;

        [Header("Code Driven Animation")]
        public Animator CharacterAnimator;
        public AnimationClip IdleAnimation;
        public AnimationClip WalkAnimation;
        public AnimationClip RunAnimation;
        public AnimationClip JumpAnimation;
        public AnimationClip FallAnimation;
        [Min(0f)]
        public float AnimationBlendDuration = 0.15f;
        [Range(0f, 1f)]
        public float JumpAirbornePose = 0.5f;

        [Header("Player")]
        public float MoveSpeed = 2.0f;

        public float SprintSpeed = 5.335f;

        [Range(0.0f, 0.3f)]
        public float RotationSmoothTime = 0.12f;

        public float SpeedChangeRate = 10.0f;

        public AudioClip LandingAudioClip;
        public AudioClip[] FootstepAudioClips;
        [Range(0, 1)]
        public float FootstepAudioVolume = 0.5f;

        [Space(10)]
        public float JumpHeight = 1.2f;
        public float Gravity = -15.0f;

        [Space(10)]
        public float JumpTimeout = 0.50f;
        public float FallTimeout = 0.15f;

        [Header("Player Grounded")]
        public bool Grounded = true;
        public float GroundedOffset = -0.14f;
        public float GroundedRadius = 0.28f;
        public LayerMask GroundLayers;

        [Header("Cinemachine")]
        public GameObject CinemachineCameraTarget;
        public float TopClamp = 70.0f;
        public float BottomClamp = -30.0f;
        public float CameraAngleOverride;
        public bool LockCameraPosition;
        private ThirdPersonAnimationPlayer _animationPlayer;
        private float _cinemachineTargetPitch;

        // cinemachine
        private float _cinemachineTargetYaw;
        private CharacterController _controller;
        private float _fallTimeoutDelta;
        private PlayerInputs _input;
        private float _jumpTakeoffVelocity;

        // timeout deltatime
        private float _jumpTimeoutDelta;
        private GameObject _mainCamera;

#if ENABLE_INPUT_SYSTEM
        private PlayerInput _playerInput;
#endif
        private float _rotationVelocity;

        // player
        private float _speed;

        private bool _started;
        private float _targetRotation;
        private readonly float _terminalVelocity = 53.0f;
        private float _verticalVelocity;

        public CharacterState CurrentState { get; private set; } = CharacterState.Idle;

        private bool IsCurrentDeviceMouse
        {
            get
            {
#if ENABLE_INPUT_SYSTEM
                return _playerInput != null && _playerInput.currentControlScheme == "KeyboardMouse";
#else
				return false;
#endif
            }
        }

        private void OnEnable()
        {
            if (_started) InitializeAnimation();
        }

        private void Awake()
        {
            if (_mainCamera == null) _mainCamera = GameObject.FindGameObjectWithTag("MainCamera");
        }

        private void Start()
        {
            if (CinemachineCameraTarget != null) _cinemachineTargetYaw = CinemachineCameraTarget.transform.rotation.eulerAngles.y;

            _controller = GetComponent<CharacterController>();
            _input = GetComponent<PlayerInputs>();
#if ENABLE_INPUT_SYSTEM
            _playerInput = GetComponent<PlayerInput>();
#else
			Debug.LogError( "Starter Assets package is missing dependencies. Please use Tools/Starter Assets/Reinstall Dependencies to fix it");
#endif

            // reset our timeouts on start
            _jumpTimeoutDelta = JumpTimeout;
            _fallTimeoutDelta = FallTimeout;
            _started = true;
            InitializeAnimation();
        }

        private void Update()
        {
            GroundedCheck();
            JumpAndGravity();
            Move();
            GroundedCheck();
            UpdateCharacterState();

            float jumpProgress = _jumpTakeoffVelocity > 0f ? Mathf.Clamp01(1f - _verticalVelocity / _jumpTakeoffVelocity) : 1f;
            _animationPlayer?.Tick(Time.deltaTime, jumpProgress);
        }

        private void LateUpdate()
        {
            CameraRotation();
        }


        private void OnDisable()
        {
            _animationPlayer?.Dispose();
            _animationPlayer = null;
        }

        private void OnDrawGizmosSelected()
        {
            var transparentGreen = new Color(0.0f, 1.0f, 0.0f, 0.35f);
            var transparentRed = new Color(1.0f, 0.0f, 0.0f, 0.35f);

            Gizmos.color = Grounded ? transparentGreen : transparentRed;
            Gizmos.DrawSphere(new Vector3(transform.position.x, transform.position.y - GroundedOffset, transform.position.z), GroundedRadius);
        }

        private void InitializeAnimation()
        {
            if (CharacterAnimator == null)
                foreach (Animator candidate in GetComponentsInChildren<Animator>())
                {
                    if (candidate.enabled)
                    {
                        CharacterAnimator = candidate;
                        if (candidate.gameObject != gameObject) break;
                    }
                }

            if (CharacterAnimator == null) return;
            if (IdleAnimation == null || WalkAnimation == null || RunAnimation == null || JumpAnimation == null)
            {
                Debug.LogWarning("[ThirdPersonController] Assign Idle, Walk, Run and Jump animation clips to enable code driven animation.", this);
                return;
            }

            _animationPlayer = new ThirdPersonAnimationPlayer(CharacterAnimator,
                IdleAnimation, WalkAnimation, RunAnimation, JumpAnimation, FallAnimation,
                AnimationBlendDuration, JumpAirbornePose);
            _animationPlayer.SetState(CurrentState);
        }

        private void UpdateCharacterState()
        {
            if (!Grounded)
            {
                if (_verticalVelocity > 0f) CurrentState = CharacterState.Jump;
                else if (CurrentState == CharacterState.Jump || _fallTimeoutDelta <= 0f) CurrentState = CharacterState.Fall;
            }
            else
            {
                bool wasAirborne = CurrentState == CharacterState.Jump || CurrentState == CharacterState.Fall;
                CurrentState = _speed < 0.05f ? CharacterState.Idle : _input.sprint ? CharacterState.Run : CharacterState.Walk;
                if (wasAirborne) PlayLandingAudio();
            }

            _animationPlayer?.SetState(CurrentState);
        }

        private void GroundedCheck()
        {
            var spherePosition = new Vector3(transform.position.x, transform.position.y - GroundedOffset, transform.position.z);
            Grounded = _verticalVelocity <= 0f && Physics.CheckSphere(
                spherePosition, GroundedRadius, GroundLayers, QueryTriggerInteraction.Ignore);
        }

        private void CameraRotation()
        {
            if (CinemachineCameraTarget == null) return;

            if (_input.look.sqrMagnitude >= _threshold && !LockCameraPosition)
            {
                float deltaTimeMultiplier = IsCurrentDeviceMouse ? 1.0f : Time.deltaTime;

                _cinemachineTargetYaw += _input.look.x * deltaTimeMultiplier;
                _cinemachineTargetPitch += _input.look.y * deltaTimeMultiplier;
            }

            _cinemachineTargetYaw = ClampAngle(_cinemachineTargetYaw, float.MinValue, float.MaxValue);
            _cinemachineTargetPitch = ClampAngle(_cinemachineTargetPitch, BottomClamp, TopClamp);

            CinemachineCameraTarget.transform.rotation = Quaternion.Euler(_cinemachineTargetPitch + CameraAngleOverride, _cinemachineTargetYaw, 0.0f);
        }

        private void Move()
        {
            float inputMagnitude = _input.analogMovement ? Mathf.Clamp01(_input.move.magnitude) : 1f;
            float targetSpeed = (_input.sprint ? SprintSpeed : MoveSpeed) * inputMagnitude;

            if (_input.move == Vector2.zero) targetSpeed = 0.0f;
            float currentHorizontalSpeed = new Vector3(_controller.velocity.x, 0.0f, _controller.velocity.z).magnitude;

            float speedOffset = 0.1f;
            if (currentHorizontalSpeed < targetSpeed - speedOffset || currentHorizontalSpeed > targetSpeed + speedOffset)
            {
                _speed = Mathf.Lerp(currentHorizontalSpeed, targetSpeed,
                    Time.deltaTime * SpeedChangeRate);

                _speed = Mathf.Round(_speed * 1000f) / 1000f;
            }
            else
                _speed = targetSpeed;

            Vector3 inputDirection = new Vector3(_input.move.x, 0.0f, _input.move.y).normalized;

            if (_input.move != Vector2.zero)
            {
                _targetRotation = Mathf.Atan2(inputDirection.x, inputDirection.z) * Mathf.Rad2Deg +
                                  (_mainCamera != null ? _mainCamera.transform.eulerAngles.y : 0f);
                float rotation = Mathf.SmoothDampAngle(transform.eulerAngles.y, _targetRotation, ref _rotationVelocity,
                    RotationSmoothTime);

                transform.rotation = Quaternion.Euler(0.0f, rotation, 0.0f);
            }

            Vector3 targetDirection = Quaternion.Euler(0.0f, _targetRotation, 0.0f) * Vector3.forward;
            CollisionFlags collisions = _controller.Move(
                targetDirection.normalized * (_speed * Time.deltaTime) + new Vector3(0.0f, _verticalVelocity, 0.0f) * Time.deltaTime);
            if ((collisions & CollisionFlags.Above) != 0 && _verticalVelocity > 0f) _verticalVelocity = 0f;
        }

        private void JumpAndGravity()
        {
            if (Grounded)
            {
                _fallTimeoutDelta = FallTimeout;

                if (_verticalVelocity < 0.0f)
                    _verticalVelocity = -2f;

                if (_input.jump && _jumpTimeoutDelta <= 0.0f)
                {
                    _verticalVelocity = Mathf.Sqrt(JumpHeight * -2f * Gravity);
                    _jumpTakeoffVelocity = _verticalVelocity;
                    _input.jump = false;
                    Grounded = false;
                    _jumpTimeoutDelta = JumpTimeout;
                }

                if (_jumpTimeoutDelta >= 0.0f)
                    _jumpTimeoutDelta -= Time.deltaTime;
            }
            else
            {
                _jumpTimeoutDelta = JumpTimeout;

                if (_fallTimeoutDelta >= 0.0f)
                    _fallTimeoutDelta -= Time.deltaTime;
                _input.jump = false;
            }

            _verticalVelocity = Mathf.Max(_verticalVelocity + Gravity * Time.deltaTime, -_terminalVelocity);
        }

        private static float ClampAngle(float lfAngle, float lfMin, float lfMax)
        {
            if (lfAngle < -360f) lfAngle += 360f;
            if (lfAngle > 360f) lfAngle -= 360f;
            return Mathf.Clamp(lfAngle, lfMin, lfMax);
        }

        private void OnFootstep(AnimationEvent animationEvent)
        {
            if (animationEvent.animatorClipInfo.weight > 0.5f)
                if (FootstepAudioClips is { Length: > 0 })
                {
                    int index = Random.Range(0, FootstepAudioClips.Length);
                    AudioSource.PlayClipAtPoint(FootstepAudioClips[index], transform.TransformPoint(_controller.center),
                        FootstepAudioVolume);
                }
        }

        private void OnLand(AnimationEvent animationEvent)
        {
            if (animationEvent.animatorClipInfo.weight > 0.5f)
                PlayLandingAudio();
        }

        private void PlayLandingAudio()
        {
            if (LandingAudioClip)
                AudioSource.PlayClipAtPoint(LandingAudioClip, transform.TransformPoint(_controller.center),
                    FootstepAudioVolume);
        }
    }
}
