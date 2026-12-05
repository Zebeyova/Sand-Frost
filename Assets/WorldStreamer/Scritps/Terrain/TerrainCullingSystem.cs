using UnityEngine;
using System.Collections;


namespace WorldStreamer2
{
    /// <summary>
    /// Terrain culling system.
    /// </summary>
    public class TerrainCullingSystem : MonoBehaviour
    {

        [Tooltip("Max view distance is referred from camera to terrain center point")]



        /// <summary>
        /// The bounding distance - Max view distance is referred from camera to terrain center point.
        /// </summary>
        public float renderingDistance = 10000;


        float sphereSize = 0.5f;

        Terrain terrain;

        CullingGroup group;
        BoundingSphere[] spheres = new BoundingSphere[1000];

        Vector3 offsetVector;
        Vector3 offsetVectorUp;
        Camera mainCamera;
        int heightSphereNumber;

        //[HideInInspector]
        //public bool disableTrees = false;

        /// <summary>
        /// Start this instance, generates culling group and finds terrain.
        /// </summary>
        void Start()
        {
            terrain = GetComponent<Terrain>();
            if (terrain != null)
            {

                if (terrain.terrainData.size.x > terrain.terrainData.size.z)
                    sphereSize = terrain.terrainData.size.x * 0.75f;
                else
                    sphereSize = terrain.terrainData.size.z * 0.75f;



                offsetVector = new Vector3(terrain.terrainData.size.x, 0, terrain.terrainData.size.z) * 0.5f;


                heightSphereNumber = 2 * (int)(terrain.terrainData.size.y / (float)sphereSize);
                heightSphereNumber = Mathf.Max(1, heightSphereNumber);
                offsetVectorUp = new Vector3(0, sphereSize * 0.5f, 0);

                InitializeCullingGroup();



            }
            else
                Debug.LogError("TerrainCullingSystem: no terrain on game object " + gameObject.name);


        }

        private void OnEnable()
        {
            if (terrain != null && group == null && heightSphereNumber > 0)
                InitializeCullingGroup();
        }

        private void InitializeCullingGroup()
        {
            group = new CullingGroup();
            mainCamera = Camera.main;
            group.targetCamera = mainCamera;

            for (int i = 0; i < heightSphereNumber; i++)
                spheres[i] = new BoundingSphere(transform.position + offsetVector + i * offsetVectorUp, sphereSize);

            group.SetBoundingSpheres(spheres);
            group.SetBoundingSphereCount(heightSphereNumber);
            group.onStateChanged = StateChangedMethod;
            group.SetBoundingDistances(new[] { renderingDistance });

            if (mainCamera != null)
                group.SetDistanceReferencePoint(mainCamera.transform);

            Invoke(nameof(CheckVisibility), 0.1f);
        }

        void OnDrawGizmosSelected()
        {
            Gizmos.color = Color.red;

            for (int i = 0; i < heightSphereNumber; i++)
            {
                Gizmos.DrawWireSphere(transform.position + offsetVector + i * offsetVectorUp, sphereSize);

            }

        }

        /// <summary>
        /// Checks visibility by hand
        /// </summary>
        void CheckVisibility()
        {
            if (terrain == null || group == null) return;

            // A missing main camera can happen while the runtime camera is being replaced.
            // Keep terrain rendered during that transition so only its collider remains visible.
            bool visible = mainCamera == null;
            for (int i = 0; i < heightSphereNumber; i++)
            {
                if (visible) break;
                if (group.IsVisible(i))
                {
                    visible = true;
                    break;
                }
            }

            SetTerrainVisibility(visible);

        }

        /// <summary>
        /// sets object possition, and checks camera change;
        /// </summary>
        public void Update()
        {
            if (group == null) return;

            for (int i = 0; i < heightSphereNumber; i++)
            {
                spheres[i] = new BoundingSphere(transform.position + offsetVector + i * offsetVectorUp, sphereSize);
            }

            Camera currentCamera = Camera.main;
            if (mainCamera != currentCamera)
            {
                mainCamera = currentCamera;
                group.targetCamera = mainCamera;
                if (mainCamera != null)
                    group.SetDistanceReferencePoint(mainCamera.transform);

                CheckVisibility();
            }

        }

        /// <summary>
        /// Event on cilling group change
        /// </summary>
        /// <param name="evt">Evt.</param>
        private void StateChangedMethod(CullingGroupEvent evt)
        {
            if (terrain == null || group == null) return;

            bool visible = mainCamera == null;
            for (int i = 0; i < heightSphereNumber; i++)
            {
                if (visible) break;
                if (group.IsVisible(i))
                {
                    visible = true;
                    break;
                }
            }

            SetTerrainVisibility(visible);
        }

        private void SetTerrainVisibility(bool visible)
        {
            terrain.drawHeightmap = visible;
            terrain.drawTreesAndFoliage = visible;

        }

        /// <summary>
        /// Raises the disable event.
        /// </summary>
        void OnDisable()
        {
            if (terrain != null)
                SetTerrainVisibility(true);

            if (group != null)
            {
                group.Dispose();
                group = null;
            }
        }


    }
}
