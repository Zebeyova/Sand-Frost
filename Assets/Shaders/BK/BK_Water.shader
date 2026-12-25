// Standalone Universal Render Pipeline shader.
Shader "BK/Water"
{
	Properties
	{
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		_DistanceFade("Distance Fade", Float) = 1000
		_DistanceFadeOffset("Distance Fade Offset", Float) = 500
		[Space(10)][Header(Main Parameters)][Space(10)]_NormalMap("Normal", 2D) = "bump" {}
		_NormalPower("Normal Power", Range( 0 , 1)) = 1
		_RefractionPower("Refraction Power", Range( 0 , 5)) = 1
		_NormalScale("Normal Scale", Float) = 1
		_NormalSpeed("Normal Speed", Float) = 0.1
		_NormalDirection("Normal Direction", Vector) = (1,0,-1,0.2)
		[Space(10)][Header(Foam)][Space(10)]_FoamMask("Foam Mask", 2D) = "white" {}
		_FoamDistance("Foam Distance", Range( 0 , 100)) = 1
		_FoamPower("Foam Power", Range( 0 , 1)) = 1
		_FoamScale("Foam Scale", Float) = 1
		_FoamSpeed("Foam Speed", Float) = 0.1
		[Space(30)]_EdgesFade("Edges Fade", Float) = 0.1
		_ShallowColor("Shallow Color (RGBA)", Color) = (0,0.6810271,0.6886792,1)
		_DepthColor("Depth Color (RGBA)", Color) = (0.1282781,0.265286,0.4433962,1)
		_Depth("Depth", Float) = 1
		[Space(10)][Header(Caustics)][Space(10)]_CausticsColor("Caustics Color", Color) = (0.2666667,0.4509804,0.5647059,1)
		_CausticsScale("Caustics Scale", Float) = 0.5
		_CausticsSpeed("Caustics Speed", Float) = 2
		_CausticsOffset("Caustics Offset", Float) = 0
		[Space(10)][Header(Waves)][Space(10)]_WavesHeight("Waves Height", Float) = 25
		_WavesSpeed("Waves Speed", Float) = 5
		_WavesScale("Waves Scale", Float) = 10
		[Space(10)][Header(Tesselation)][Space(10)]_TesselationPower("Tesselation Power", Range( 1 , 128)) = 1
		_DistanceMin("Distance Min", Float) = 10
		_DistanceMax("Distance Max", Range( 0 , 200)) = 100
		[Space(10)][Header(Metallic Smoothness)][Space(10)]_MetallicPower("Metallic Power", Range( 0 , 1)) = 1
		_SmoothnessPower("Smoothness Power", Range( 0 , 1)) = 1

		[HideInInspector][ToggleOff] _SpecularHighlights("Specular Highlights", Float) = 1
		[HideInInspector][ToggleOff] _EnvironmentReflections("Environment Reflections", Float) = 1
		[HideInInspector][ToggleOff] _ReceiveShadows("Receive Shadows", Float) = 1.0

		[HideInInspector] _QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector] _QueueControl("_QueueControl", Float) = -1

        [HideInInspector][NoScaleOffset] unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}

	}

	SubShader
	{
		LOD 0

		Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" "UniversalMaterialType"="Lit" }

		Cull Off
		ZWrite Off
		ZTest LEqual
		Offset 0 , 0
		AlphaToMask Off

		HLSLINCLUDE
		#pragma target 4.5
		#pragma prefer_hlslcc gles
		// ensure rendering platforms toggle list is visible

		#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
		#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Filtering.hlsl"
		ENDHLSL

		Pass
		{

			Name "Forward"
			Tags { "LightMode"="UniversalForward" }

			Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#pragma multi_compile_fragment _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile _ LOD_FADE_CROSSFADE
			#pragma multi_compile_fog

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1
			#define REQUIRE_OPAQUE_TEXTURE 1

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
            #pragma multi_compile _ EVALUATE_SH_MIXED EVALUATE_SH_VERTEX
			#pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
			#pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
			#pragma multi_compile _ _LIGHT_LAYERS
			#pragma multi_compile_fragment _ _LIGHT_COOKIES
			#pragma multi_compile _ _CLUSTER_LIGHT_LOOP

			#pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
			#pragma multi_compile _ SHADOWS_SHADOWMASK
			#pragma multi_compile _ DIRLIGHTMAP_COMBINED
			#pragma multi_compile _ LIGHTMAP_ON
			#pragma multi_compile _ DYNAMICLIGHTMAP_ON
			#pragma multi_compile _ USE_LEGACY_LIGHTMAPS

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_FORWARD

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ProbeVolumeVariants.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#if defined(UNITY_INSTANCING_ENABLED) && defined(_TERRAIN_INSTANCED_PERPIXEL_NORMAL)
				#define ENABLE_TERRAIN_PERPIXEL_NORMAL
			#endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float4 lightmapUVOrVertexSH : TEXCOORD1;
					half4 fogFactorAndVertexLight : TEXCOORD2;
				float4 tSpace0 : TEXCOORD3;
				float4 tSpace1 : TEXCOORD4;
				float4 tSpace2 : TEXCOORD5;
				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					float4 shadowCoord : TEXCOORD6;
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
					float2 dynamicLightmapUV : TEXCOORD7;
				#endif
				#if defined(USE_APV_PROBE_OCCLUSION)
					float4 probeOcclusion : TEXCOORD8;
				#endif
				float4 effectTexcoord9 : TEXCOORD9;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);
			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			inline float4 ComputeBKGrabScreenPos( float4 pos )
			{
				#if UNITY_UV_STARTS_AT_TOP
				float scale = -1.0;
				#else
				float scale = 1.0;
				#endif
				float4 o = pos;
				o.y = pos.w * 0.5f;
				o.y = ( pos.y - o.y ) * _ProjectionParams.x * scale + o.y;
				return o;
			}

					float2 voronoihash110( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi110( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash110( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			float2 UnStereo( float2 UV )
			{
				#if UNITY_SINGLE_PASS_STEREO
				float4 scaleOffset = unity_StereoScaleOffset[ unity_StereoEyeIndex ];
				UV.xy = (UV.xy - scaleOffset.zw) / scaleOffset.xy;
				#endif
				return UV;
			}

			float3 InvertDepthDirURP75_g1( float3 In )
			{
				float3 result = In;
				result *= float3(1,1,-1);
				return result;
			}

					float2 voronoihash129( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi129( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash129( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord9.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.yzw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );
				VertexNormalInputs normalInput = GetVertexNormalInputs( input.normalOS, input.tangentOS );

				output.tSpace0 = float4( normalInput.normalWS, vertexInput.positionWS.x );
				output.tSpace1 = float4( normalInput.tangentWS, vertexInput.positionWS.y );
				output.tSpace2 = float4( normalInput.bitangentWS, vertexInput.positionWS.z );

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV(input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy);
				#else
					OUTPUT_SH(normalInput.normalWS.xyz, output.lightmapUVOrVertexSH.xyz);
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				OUTPUT_SH4( vertexInput.positionWS, normalInput.normalWS.xyz, GetWorldSpaceNormalizeViewDir( vertexInput.positionWS ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					output.lightmapUVOrVertexSH.zw = input.texcoord.xy;
					output.lightmapUVOrVertexSH.xy = input.texcoord.xy * unity_LightmapST.xy + unity_LightmapST.zw;
				#endif

					output.fogFactorAndVertexLight = 0;
					#if !defined(_FOG_FRAGMENT)
						output.fogFactorAndVertexLight.x = ComputeFogFactor(vertexInput.positionCS.z);
					#endif
					#ifdef _ADDITIONAL_LIGHTS_VERTEX
						half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );
						output.fogFactorAndVertexLight.yzw = vertexLight;
					#endif

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					output.shadowCoord = GetShadowCoord( vertexInput );
				#endif

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag ( PackedVaryings input
						#ifdef _WRITE_RENDERING_LAYERS
						, out uint outRenderingLayers : SV_Target1
						#endif
						 ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float2 sampleCoords = (input.lightmapUVOrVertexSH.zw / _TerrainHeightmapRecipSize.zw + 0.5f) * _TerrainHeightmapRecipSize.xy;
					float3 WorldNormal = TransformObjectToWorldNormal(normalize(SAMPLE_TEXTURE2D(_TerrainNormalmapTexture, sampler_TerrainNormalmapTexture, sampleCoords).rgb * 2 - 1));
					float3 WorldTangent = -cross(GetObjectToWorldMatrix()._13_23_33, WorldNormal);
					float3 WorldBiTangent = cross(WorldNormal, -WorldTangent);
				#else
					float3 WorldNormal = normalize( input.tSpace0.xyz );
					float3 WorldTangent = input.tSpace1.xyz;
					float3 WorldBiTangent = input.tSpace2.xyz;
				#endif

				float3 WorldPosition = float3(input.tSpace0.w,input.tSpace1.w,input.tSpace2.w);
				float3 WorldViewDirection = GetWorldSpaceNormalizeViewDir( WorldPosition );
				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 NormalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					ShadowCoords = input.shadowCoord;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					ShadowCoords = TransformWorldToShadowCoord( WorldPosition );
				#endif

				WorldViewDirection = SafeNormalize( WorldViewDirection );

				float temp_output_368_0 = abs( WorldViewDirection.y );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float screenDepth230 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth230 = abs( ( screenDepth230 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( _FoamDistance * 0.1 ) ) );
				float screenDepth4 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth4 = abs( ( screenDepth4 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _FoamDistance ) );
				float temp_output_6_0 = ( 1.0 - ( temp_output_368_0 * distanceDepth4 ) );
				float temp_output_215_0 = ( _FoamSpeed / 100.0 );
				float2 temp_cast_0 = (temp_output_215_0).xx;
				float4 appendResult31 = (float4(WorldPosition.x , WorldPosition.z , 0.0 , 0.0));
				float4 WorldSpace32 = appendResult31;
				float4 temp_output_225_0 = ( WorldSpace32 * ( _FoamScale / 100.0 ) );
				float2 panner213 = ( 1.0 * _Time.y * temp_cast_0 + temp_output_225_0.xy);
				float2 temp_cast_2 = (temp_output_215_0).xx;
				float2 panner254 = ( 1.0 * _Time.y * temp_cast_2 + ( 1.0 - temp_output_225_0 ).xy);
				float clampResult9 = clamp( ( temp_output_377_0 * ( ( ( 1.0 - ( temp_output_368_0 * distanceDepth230 ) ) + ( temp_output_6_0 * pow( ( temp_output_6_0 * ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) ) , ( 1.0 - 0.5 ) ) ) ) * _FoamPower ) ) , 0.0 , 1.0 );
				float Edges62 = clampResult9;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( ScreenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float screenDepth95 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth95 = abs( ( screenDepth95 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _Depth ) );
				float3 temp_cast_4 = (( 1.0 - saturate( ( distanceDepth95 * abs( WorldViewDirection.y ) ) ) )).xxx;
				float3 temp_cast_5 = (( 1.0 - saturate( ( distanceDepth95 * abs( WorldViewDirection.y ) ) ) )).xxx;
				float3 gammaToLinear330 = FastSRGBToLinear( temp_cast_5 );
				float Depth98 = gammaToLinear330.x;
				float clampResult391 = clamp( Depth98 , 0.0 , 1.0 );
				float saferPower393 = abs( ( 1.0 - clampResult391 ) );
				float2 appendResult337 = (float2(_NormalDirection.x , _NormalDirection.y));
				float temp_output_106_0 = ( _NormalSpeed / 100.0 );
				float4 temp_output_68_0 = ( ( WorldSpace32 / 100.0 ) * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * ( appendResult337 * temp_output_106_0 ) + temp_output_68_0.xy);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(_NormalDirection.z , _NormalDirection.w));
				float2 panner73 = ( 1.0 * _Time.y * ( appendResult338 * ( temp_output_106_0 * 2.0 ) ) + ( temp_output_68_0 * ( _NormalScale * 1.2 ) ).xy);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float3 Normals81 = BlendNormal( unpack65 , unpack66 );
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( ( _RefractionPower * pow( saferPower393 , 2.0 ) ) / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float mulTime27 = _TimeParameters.x * _CausticsSpeed;
				float time110 = ( mulTime27 * 1.0 );
				float2 voronoiSmoothId110 = 0;
				float2 UV22_g3 = effectPositionSSNorm.xy;
				float2 localUnStereo22_g3 = UnStereo( UV22_g3 );
				float2 break64_g1 = localUnStereo22_g3;
				float depth01_69_g1 = SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy );
				#ifdef UNITY_REVERSED_Z
				float staticSwitch38_g1 = ( 1.0 - depth01_69_g1 );
				#else
				float staticSwitch38_g1 = depth01_69_g1;
				#endif
				float3 appendResult39_g1 = (float3(break64_g1.x , break64_g1.y , staticSwitch38_g1));
				float4 appendResult42_g1 = (float4((appendResult39_g1*2.0 + -1.0) , 1.0));
				float4 temp_output_43_0_g1 = mul( unity_CameraInvProjection, appendResult42_g1 );
				float3 temp_output_46_0_g1 = ( (temp_output_43_0_g1).xyz / (temp_output_43_0_g1).w );
				float3 In75_g1 = temp_output_46_0_g1;
				float3 localInvertDepthDirURP75_g1 = InvertDepthDirURP75_g1( In75_g1 );
				float4 appendResult49_g1 = (float4(localInvertDepthDirURP75_g1 , 1.0));
				float4 temp_output_348_0 = mul( unity_CameraToWorld, appendResult49_g1 );
				float2 appendResult353 = (float2(_MainLightPosition.xyz.x , _MainLightPosition.xyz.z));
				float3 worldToObj350 = mul( GetWorldToObjectMatrix(), float4( temp_output_348_0.xyz, 1 ) ).xyz;
				float2 temp_output_355_0 = ( (temp_output_348_0).xz + ( appendResult353 * -worldToObj350.y * _CausticsOffset ) );
				float2 coords110 = temp_output_355_0 * ( _CausticsScale * 0.5 );
				float2 id110 = 0;
				float2 uv110 = 0;
				float voroi110 = voronoi110( coords110, time110, id110, uv110, 0, voronoiSmoothId110 );
				float time129 = mulTime27;
				float2 voronoiSmoothId129 = 0;
				float2 coords129 = temp_output_355_0 * _CausticsScale;
				float2 id129 = 0;
				float2 uv129 = 0;
				float voroi129 = voronoi129( coords129, time129, id129, uv129, 0, voronoiSmoothId129 );
				float Caustics47 = saturate( ( voroi110 + voroi129 ) );
				float clampResult56 = clamp( Caustics47 , 0.0 , 1.0 );
				float4 lerpResult52 = lerp( _ShallowColor , _CausticsColor , clampResult56);
				float4 lerpResult326 = lerp( lerpResult52 , _DepthColor , ( 1.0 - Depth98 ));
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = lerpResult326;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 Albedo58 = ( saturate( lerpBlendMode173 ));
				float4 lerpResult100 = lerp( Albedo58 , Refraction60 , Depth98);
				float4 clampResult109 = clamp( ( Edges62 + lerpResult100 ) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );

				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord9.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float3 BaseColor = clampResult109.rgb;
				float3 Normal = Normals81;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = _MetallicPower;
				float Smoothness = _SmoothnessPower;
				float Occlusion = 1;
				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;
				float3 BakedGI = 0;
				float3 RefractionColor = 1;
				float RefractionIndex = 1;
				float3 Transmission = 1;
				float3 Translucency = 1;

				#ifdef _CLEARCOAT
					float CoatMask = 0;
					float CoatSmoothness = 0;
				#endif

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				InputData inputData = (InputData)0;
				inputData.positionWS = WorldPosition;
				inputData.positionCS = input.positionCS;
				inputData.viewDirectionWS = WorldViewDirection;

				#ifdef _NORMALMAP
						#if _NORMAL_DROPOFF_TS
							inputData.normalWS = TransformTangentToWorld(Normal, half3x3(WorldTangent, WorldBiTangent, WorldNormal));
						#elif _NORMAL_DROPOFF_OS
							inputData.normalWS = TransformObjectToWorldNormal(Normal);
						#elif _NORMAL_DROPOFF_WS
							inputData.normalWS = Normal;
						#endif
					inputData.normalWS = NormalizeNormalPerPixel(inputData.normalWS);
				#else
					inputData.normalWS = WorldNormal;
				#endif

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					inputData.shadowCoord = ShadowCoords;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					inputData.shadowCoord = TransformWorldToShadowCoord(inputData.positionWS);
				#else
					inputData.shadowCoord = float4(0, 0, 0, 0);
				#endif

					inputData.fogCoord = InitializeInputDataFog(float4(inputData.positionWS, 1.0), input.fogFactorAndVertexLight.x);
				#ifdef _ADDITIONAL_LIGHTS_VERTEX
					inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float3 SH = SampleSH(inputData.normalWS.xyz);
				#else
					float3 SH = input.lightmapUVOrVertexSH.xyz;
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, input.dynamicLightmapUV.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#elif !defined(LIGHTMAP_ON) && (defined(PROBE_VOLUMES_L1) || defined(PROBE_VOLUMES_L2))
					inputData.bakedGI = SAMPLE_GI( SH, GetAbsolutePositionWS(inputData.positionWS),
						inputData.normalWS,
						inputData.viewDirectionWS,
						input.positionCS.xy,
						input.probeOcclusion,
						inputData.shadowMask );
				#else
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#endif

				inputData.normalizedScreenSpaceUV = NormalizedScreenSpaceUV;

				#if defined(DEBUG_DISPLAY)
					#if defined(DYNAMICLIGHTMAP_ON)
						inputData.dynamicLightmapUV = input.dynamicLightmapUV.xy;
					#endif
					#if defined(LIGHTMAP_ON)
						inputData.staticLightmapUV = input.lightmapUVOrVertexSH.xy;
					#else
						inputData.vertexSH = SH;
					#endif
					#if defined(USE_APV_PROBE_OCCLUSION)
						inputData.probeOcclusion = input.probeOcclusion;
					#endif
				#endif

				SurfaceData surfaceData;
				surfaceData.albedo              = BaseColor;
				surfaceData.metallic            = saturate(Metallic);
				surfaceData.specular            = Specular;
				surfaceData.smoothness          = saturate(Smoothness),
				surfaceData.occlusion           = Occlusion,
				surfaceData.emission            = Emission,
				surfaceData.alpha               = saturate(Alpha);
				surfaceData.normalTS            = Normal;
				surfaceData.clearCoatMask       = 0;
				surfaceData.clearCoatSmoothness = 1;

				#ifdef _CLEARCOAT
					surfaceData.clearCoatMask       = saturate(CoatMask);
					surfaceData.clearCoatSmoothness = saturate(CoatSmoothness);
				#endif

				#ifdef _DBUFFER
					ApplyDecalToSurfaceData(input.positionCS, surfaceData, inputData);
				#endif

					half4 color = UniversalFragmentPBR( inputData, surfaceData);

					#ifdef TERRAIN_SPLAT_ADDPASS
						color.rgb = MixFogColor(color.rgb, half3(0,0,0), inputData.fogCoord);
					#else
						color.rgb = MixFog(color.rgb, inputData.fogCoord);
					#endif

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif

				return color;
			}
			ENDHLSL
		}

		Pass
		{

			Name "ShadowCaster"
			Tags { "LightMode"="ShadowCaster" }

			ZWrite On
			ZTest LEqual
			AlphaToMask Off
			ColorMask 0

			HLSLPROGRAM

			#pragma multi_compile _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_SHADOWCASTER

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			float3 _LightDirection;
			float3 _LightPosition;

			PackedVaryings VertexFunction( Attributes input )
			{
				PackedVaryings output;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord3.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.yzw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;
					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );
				float3 normalWS = TransformObjectToWorldDir(input.normalOS);

				#if _CASTING_PUNCTUAL_LIGHT_SHADOW
					float3 lightDirectionWS = normalize(_LightPosition - positionWS);
				#else
					float3 lightDirectionWS = _LightDirection;
				#endif

				float4 positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, lightDirectionWS));

				//code for UNITY_REVERSED_Z is moved into Shadows.hlsl from 6000.0.22 and or higher
				positionCS = ApplyShadowClamping(positionCS);

				output.positionCS = positionCS;
				output.clipPosV = positionCS;
				output.positionWS = positionWS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input
						 ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float3 WorldPosition = input.positionWS;
				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord3.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;

				#ifdef _ALPHATEST_ON
					#ifdef _ALPHATEST_SHADOW_ON
						clip(Alpha - AlphaClipThresholdShadow);
					#else
						clip(Alpha - AlphaClipThreshold);
					#endif
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				return 0;
			}
			ENDHLSL
		}

		Pass
		{

			Name "DepthOnly"
			Tags { "LightMode"="DepthOnly" }

			ZWrite On
			ColorMask R
			AlphaToMask Off

			HLSLPROGRAM

			#pragma multi_compile _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord3.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.yzw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				output.positionWS = vertexInput.positionWS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input
						 ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float3 WorldPosition = input.positionWS;
				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord3.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				return 0;
			}
			ENDHLSL
		}

		Pass
		{

			Name "Meta"
			Tags { "LightMode"="Meta" }

			Cull Off

			HLSLPROGRAM
			#pragma multi_compile_fragment _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1
			#define REQUIRE_OPAQUE_TEXTURE 1

			#pragma shader_feature EDITOR_VISUALIZATION

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_META

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MetaInput.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 texcoord0 : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
					float3 positionWS : TEXCOORD0;
				#ifdef EDITOR_VISUALIZATION
					float4 VizUV : TEXCOORD2;
					float4 LightCoord : TEXCOORD3;
				#endif
				float4 effectTexcoord4 : TEXCOORD4;
				float4 effectTexcoord5 : TEXCOORD5;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);
			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			inline float4 ComputeBKGrabScreenPos( float4 pos )
			{
				#if UNITY_UV_STARTS_AT_TOP
				float scale = -1.0;
				#else
				float scale = 1.0;
				#endif
				float4 o = pos;
				o.y = pos.w * 0.5f;
				o.y = ( pos.y - o.y ) * _ProjectionParams.x * scale + o.y;
				return o;
			}

					float2 voronoihash110( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi110( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash110( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			float2 UnStereo( float2 UV )
			{
				#if UNITY_SINGLE_PASS_STEREO
				float4 scaleOffset = unity_StereoScaleOffset[ unity_StereoEyeIndex ];
				UV.xy = (UV.xy - scaleOffset.zw) / scaleOffset.xy;
				#endif
				return UV;
			}

			float3 InvertDepthDirURP75_g1( float3 In )
			{
				float3 result = In;
				result *= float3(1,1,-1);
				return result;
			}

					float2 voronoihash129( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi129( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash129( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord4 = screenPos;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord5.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.yzw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

					output.positionWS = positionWS;

				output.positionCS = MetaVertexPosition( input.positionOS, input.texcoord1.xy, input.texcoord1.xy, unity_LightmapST, unity_DynamicLightmapST );

				#ifdef EDITOR_VISUALIZATION
					float2 VizUV = 0;
					float4 LightCoord = 0;
					UnityEditorVizData(input.positionOS.xyz, input.texcoord0.xy, input.texcoord1.xy, input.texcoord2.xy, VizUV, LightCoord);
					output.VizUV = float4(VizUV, 0, 0);
					output.LightCoord = LightCoord;
				#endif

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 screenPos = input.effectTexcoord4;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float screenDepth230 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth230 = abs( ( screenDepth230 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( _FoamDistance * 0.1 ) ) );
				float screenDepth4 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth4 = abs( ( screenDepth4 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _FoamDistance ) );
				float temp_output_6_0 = ( 1.0 - ( temp_output_368_0 * distanceDepth4 ) );
				float temp_output_215_0 = ( _FoamSpeed / 100.0 );
				float2 temp_cast_0 = (temp_output_215_0).xx;
				float4 appendResult31 = (float4(WorldPosition.x , WorldPosition.z , 0.0 , 0.0));
				float4 WorldSpace32 = appendResult31;
				float4 temp_output_225_0 = ( WorldSpace32 * ( _FoamScale / 100.0 ) );
				float2 panner213 = ( 1.0 * _Time.y * temp_cast_0 + temp_output_225_0.xy);
				float2 temp_cast_2 = (temp_output_215_0).xx;
				float2 panner254 = ( 1.0 * _Time.y * temp_cast_2 + ( 1.0 - temp_output_225_0 ).xy);
				float clampResult9 = clamp( ( temp_output_377_0 * ( ( ( 1.0 - ( temp_output_368_0 * distanceDepth230 ) ) + ( temp_output_6_0 * pow( ( temp_output_6_0 * ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) ) , ( 1.0 - 0.5 ) ) ) ) * _FoamPower ) ) , 0.0 , 1.0 );
				float Edges62 = clampResult9;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( screenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float screenDepth95 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth95 = abs( ( screenDepth95 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _Depth ) );
				float3 temp_cast_4 = (( 1.0 - saturate( ( distanceDepth95 * abs( effectViewDirWS.y ) ) ) )).xxx;
				float3 temp_cast_5 = (( 1.0 - saturate( ( distanceDepth95 * abs( effectViewDirWS.y ) ) ) )).xxx;
				float3 gammaToLinear330 = FastSRGBToLinear( temp_cast_5 );
				float Depth98 = gammaToLinear330.x;
				float clampResult391 = clamp( Depth98 , 0.0 , 1.0 );
				float saferPower393 = abs( ( 1.0 - clampResult391 ) );
				float2 appendResult337 = (float2(_NormalDirection.x , _NormalDirection.y));
				float temp_output_106_0 = ( _NormalSpeed / 100.0 );
				float4 temp_output_68_0 = ( ( WorldSpace32 / 100.0 ) * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * ( appendResult337 * temp_output_106_0 ) + temp_output_68_0.xy);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(_NormalDirection.z , _NormalDirection.w));
				float2 panner73 = ( 1.0 * _Time.y * ( appendResult338 * ( temp_output_106_0 * 2.0 ) ) + ( temp_output_68_0 * ( _NormalScale * 1.2 ) ).xy);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float3 Normals81 = BlendNormal( unpack65 , unpack66 );
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( ( _RefractionPower * pow( saferPower393 , 2.0 ) ) / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float mulTime27 = _TimeParameters.x * _CausticsSpeed;
				float time110 = ( mulTime27 * 1.0 );
				float2 voronoiSmoothId110 = 0;
				float2 UV22_g3 = effectPositionSSNorm.xy;
				float2 localUnStereo22_g3 = UnStereo( UV22_g3 );
				float2 break64_g1 = localUnStereo22_g3;
				float depth01_69_g1 = SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy );
				#ifdef UNITY_REVERSED_Z
				float staticSwitch38_g1 = ( 1.0 - depth01_69_g1 );
				#else
				float staticSwitch38_g1 = depth01_69_g1;
				#endif
				float3 appendResult39_g1 = (float3(break64_g1.x , break64_g1.y , staticSwitch38_g1));
				float4 appendResult42_g1 = (float4((appendResult39_g1*2.0 + -1.0) , 1.0));
				float4 temp_output_43_0_g1 = mul( unity_CameraInvProjection, appendResult42_g1 );
				float3 temp_output_46_0_g1 = ( (temp_output_43_0_g1).xyz / (temp_output_43_0_g1).w );
				float3 In75_g1 = temp_output_46_0_g1;
				float3 localInvertDepthDirURP75_g1 = InvertDepthDirURP75_g1( In75_g1 );
				float4 appendResult49_g1 = (float4(localInvertDepthDirURP75_g1 , 1.0));
				float4 temp_output_348_0 = mul( unity_CameraToWorld, appendResult49_g1 );
				float2 appendResult353 = (float2(_MainLightPosition.xyz.x , _MainLightPosition.xyz.z));
				float3 worldToObj350 = mul( GetWorldToObjectMatrix(), float4( temp_output_348_0.xyz, 1 ) ).xyz;
				float2 temp_output_355_0 = ( (temp_output_348_0).xz + ( appendResult353 * -worldToObj350.y * _CausticsOffset ) );
				float2 coords110 = temp_output_355_0 * ( _CausticsScale * 0.5 );
				float2 id110 = 0;
				float2 uv110 = 0;
				float voroi110 = voronoi110( coords110, time110, id110, uv110, 0, voronoiSmoothId110 );
				float time129 = mulTime27;
				float2 voronoiSmoothId129 = 0;
				float2 coords129 = temp_output_355_0 * _CausticsScale;
				float2 id129 = 0;
				float2 uv129 = 0;
				float voroi129 = voronoi129( coords129, time129, id129, uv129, 0, voronoiSmoothId129 );
				float Caustics47 = saturate( ( voroi110 + voroi129 ) );
				float clampResult56 = clamp( Caustics47 , 0.0 , 1.0 );
				float4 lerpResult52 = lerp( _ShallowColor , _CausticsColor , clampResult56);
				float4 lerpResult326 = lerp( lerpResult52 , _DepthColor , ( 1.0 - Depth98 ));
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = lerpResult326;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 Albedo58 = ( saturate( lerpBlendMode173 ));
				float4 lerpResult100 = lerp( Albedo58 , Refraction60 , Depth98);
				float4 clampResult109 = clamp( ( Edges62 + lerpResult100 ) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );

				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord5.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float3 BaseColor = clampResult109.rgb;
				float3 Emission = 0;
				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				MetaInput metaInput = (MetaInput)0;
				metaInput.Albedo = BaseColor;
				metaInput.Emission = Emission;
				#ifdef EDITOR_VISUALIZATION
					metaInput.VizUV = input.VizUV.xy;
					metaInput.LightCoord = input.LightCoord;
				#endif

				return UnityMetaFragment(metaInput);
			}
			ENDHLSL
		}

		Pass
		{

			Name "Universal2D"
			Tags { "LightMode"="Universal2D" }

			Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#pragma multi_compile_fragment _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1
			#define REQUIRE_OPAQUE_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_2D

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
					float3 positionWS : TEXCOORD0;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);
			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			inline float4 ComputeBKGrabScreenPos( float4 pos )
			{
				#if UNITY_UV_STARTS_AT_TOP
				float scale = -1.0;
				#else
				float scale = 1.0;
				#endif
				float4 o = pos;
				o.y = pos.w * 0.5f;
				o.y = ( pos.y - o.y ) * _ProjectionParams.x * scale + o.y;
				return o;
			}

					float2 voronoihash110( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi110( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash110( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			float2 UnStereo( float2 UV )
			{
				#if UNITY_SINGLE_PASS_STEREO
				float4 scaleOffset = unity_StereoScaleOffset[ unity_StereoEyeIndex ];
				UV.xy = (UV.xy - scaleOffset.zw) / scaleOffset.xy;
				#endif
				return UV;
			}

			float3 InvertDepthDirURP75_g1( float3 In )
			{
				float3 result = In;
				result *= float3(1,1,-1);
				return result;
			}

					float2 voronoihash129( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi129( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash129( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_TRANSFER_INSTANCE_ID( input, output );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord2 = screenPos;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord3.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.yzw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

					output.positionWS = vertexInput.positionWS;

				output.positionCS = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 screenPos = input.effectTexcoord2;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float screenDepth230 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth230 = abs( ( screenDepth230 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( _FoamDistance * 0.1 ) ) );
				float screenDepth4 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth4 = abs( ( screenDepth4 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _FoamDistance ) );
				float temp_output_6_0 = ( 1.0 - ( temp_output_368_0 * distanceDepth4 ) );
				float temp_output_215_0 = ( _FoamSpeed / 100.0 );
				float2 temp_cast_0 = (temp_output_215_0).xx;
				float4 appendResult31 = (float4(WorldPosition.x , WorldPosition.z , 0.0 , 0.0));
				float4 WorldSpace32 = appendResult31;
				float4 temp_output_225_0 = ( WorldSpace32 * ( _FoamScale / 100.0 ) );
				float2 panner213 = ( 1.0 * _Time.y * temp_cast_0 + temp_output_225_0.xy);
				float2 temp_cast_2 = (temp_output_215_0).xx;
				float2 panner254 = ( 1.0 * _Time.y * temp_cast_2 + ( 1.0 - temp_output_225_0 ).xy);
				float clampResult9 = clamp( ( temp_output_377_0 * ( ( ( 1.0 - ( temp_output_368_0 * distanceDepth230 ) ) + ( temp_output_6_0 * pow( ( temp_output_6_0 * ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) ) , ( 1.0 - 0.5 ) ) ) ) * _FoamPower ) ) , 0.0 , 1.0 );
				float Edges62 = clampResult9;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( screenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float screenDepth95 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth95 = abs( ( screenDepth95 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _Depth ) );
				float3 temp_cast_4 = (( 1.0 - saturate( ( distanceDepth95 * abs( effectViewDirWS.y ) ) ) )).xxx;
				float3 temp_cast_5 = (( 1.0 - saturate( ( distanceDepth95 * abs( effectViewDirWS.y ) ) ) )).xxx;
				float3 gammaToLinear330 = FastSRGBToLinear( temp_cast_5 );
				float Depth98 = gammaToLinear330.x;
				float clampResult391 = clamp( Depth98 , 0.0 , 1.0 );
				float saferPower393 = abs( ( 1.0 - clampResult391 ) );
				float2 appendResult337 = (float2(_NormalDirection.x , _NormalDirection.y));
				float temp_output_106_0 = ( _NormalSpeed / 100.0 );
				float4 temp_output_68_0 = ( ( WorldSpace32 / 100.0 ) * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * ( appendResult337 * temp_output_106_0 ) + temp_output_68_0.xy);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(_NormalDirection.z , _NormalDirection.w));
				float2 panner73 = ( 1.0 * _Time.y * ( appendResult338 * ( temp_output_106_0 * 2.0 ) ) + ( temp_output_68_0 * ( _NormalScale * 1.2 ) ).xy);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float3 Normals81 = BlendNormal( unpack65 , unpack66 );
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( ( _RefractionPower * pow( saferPower393 , 2.0 ) ) / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float mulTime27 = _TimeParameters.x * _CausticsSpeed;
				float time110 = ( mulTime27 * 1.0 );
				float2 voronoiSmoothId110 = 0;
				float2 UV22_g3 = effectPositionSSNorm.xy;
				float2 localUnStereo22_g3 = UnStereo( UV22_g3 );
				float2 break64_g1 = localUnStereo22_g3;
				float depth01_69_g1 = SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy );
				#ifdef UNITY_REVERSED_Z
				float staticSwitch38_g1 = ( 1.0 - depth01_69_g1 );
				#else
				float staticSwitch38_g1 = depth01_69_g1;
				#endif
				float3 appendResult39_g1 = (float3(break64_g1.x , break64_g1.y , staticSwitch38_g1));
				float4 appendResult42_g1 = (float4((appendResult39_g1*2.0 + -1.0) , 1.0));
				float4 temp_output_43_0_g1 = mul( unity_CameraInvProjection, appendResult42_g1 );
				float3 temp_output_46_0_g1 = ( (temp_output_43_0_g1).xyz / (temp_output_43_0_g1).w );
				float3 In75_g1 = temp_output_46_0_g1;
				float3 localInvertDepthDirURP75_g1 = InvertDepthDirURP75_g1( In75_g1 );
				float4 appendResult49_g1 = (float4(localInvertDepthDirURP75_g1 , 1.0));
				float4 temp_output_348_0 = mul( unity_CameraToWorld, appendResult49_g1 );
				float2 appendResult353 = (float2(_MainLightPosition.xyz.x , _MainLightPosition.xyz.z));
				float3 worldToObj350 = mul( GetWorldToObjectMatrix(), float4( temp_output_348_0.xyz, 1 ) ).xyz;
				float2 temp_output_355_0 = ( (temp_output_348_0).xz + ( appendResult353 * -worldToObj350.y * _CausticsOffset ) );
				float2 coords110 = temp_output_355_0 * ( _CausticsScale * 0.5 );
				float2 id110 = 0;
				float2 uv110 = 0;
				float voroi110 = voronoi110( coords110, time110, id110, uv110, 0, voronoiSmoothId110 );
				float time129 = mulTime27;
				float2 voronoiSmoothId129 = 0;
				float2 coords129 = temp_output_355_0 * _CausticsScale;
				float2 id129 = 0;
				float2 uv129 = 0;
				float voroi129 = voronoi129( coords129, time129, id129, uv129, 0, voronoiSmoothId129 );
				float Caustics47 = saturate( ( voroi110 + voroi129 ) );
				float clampResult56 = clamp( Caustics47 , 0.0 , 1.0 );
				float4 lerpResult52 = lerp( _ShallowColor , _CausticsColor , clampResult56);
				float4 lerpResult326 = lerp( lerpResult52 , _DepthColor , ( 1.0 - Depth98 ));
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = lerpResult326;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 Albedo58 = ( saturate( lerpBlendMode173 ));
				float4 lerpResult100 = lerp( Albedo58 , Refraction60 , Depth98);
				float4 clampResult109 = clamp( ( Edges62 + lerpResult100 ) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );

				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord3.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float3 BaseColor = clampResult109.rgb;
				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;

				half4 color = half4(BaseColor, Alpha );

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				return color;
			}
			ENDHLSL
		}

		Pass
		{

			Name "DepthNormals"
			Tags { "LightMode"="DepthNormals" }

			ZWrite On
			Blend One Zero
			ZTest LEqual
			ZWrite On

			HLSLPROGRAM

			#pragma multi_compile _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_DEPTHNORMALSONLY
			//#define SHADERPASS SHADERPASS_DEPTHNORMALS

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float3 normalWS : TEXCOORD2;
				float4 tangentWS : TEXCOORD3;
				float4 effectTexcoord5 : TEXCOORD5;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord5.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.yzw = 0;
					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				float3 normalWS = TransformObjectToWorldNormal( input.normalOS );
				float4 tangentWS = float4( TransformObjectToWorldDir( input.tangentOS.xyz ), input.tangentOS.w );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				output.positionWS = vertexInput.positionWS;
				output.normalWS = normalWS;
				output.tangentWS = tangentWS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			void frag(	PackedVaryings input
						, out half4 outNormalWS : SV_Target0
						#ifdef _WRITE_RENDERING_LAYERS
						, out uint outRenderingLayers : SV_Target1
						#endif
						 )
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float3 WorldNormal = input.normalWS;
				float4 WorldTangent = input.tangentWS;
				float3 WorldPosition = input.positionWS;
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 appendResult337 = (float2(_NormalDirection.x , _NormalDirection.y));
				float temp_output_106_0 = ( _NormalSpeed / 100.0 );
				float4 appendResult31 = (float4(WorldPosition.x , WorldPosition.z , 0.0 , 0.0));
				float4 WorldSpace32 = appendResult31;
				float4 temp_output_68_0 = ( ( WorldSpace32 / 100.0 ) * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * ( appendResult337 * temp_output_106_0 ) + temp_output_68_0.xy);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(_NormalDirection.z , _NormalDirection.w));
				float2 panner73 = ( 1.0 * _Time.y * ( appendResult338 * ( temp_output_106_0 * 2.0 ) ) + ( temp_output_68_0 * ( _NormalScale * 1.2 ) ).xy);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float3 Normals81 = BlendNormal( unpack65 , unpack66 );

				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord5.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float3 Normal = Normals81;
				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(_GBUFFER_NORMALS_OCT)
					float2 octNormalWS = PackNormalOctQuadEncode(WorldNormal);
					float2 remappedOctNormalWS = saturate(octNormalWS * 0.5 + 0.5);
					half3 packedNormalWS = PackFloat2To888(remappedOctNormalWS);
					outNormalWS = half4(packedNormalWS, 0.0);
				#else
					#if defined(_NORMALMAP)
						#if _NORMAL_DROPOFF_TS
							float crossSign = (WorldTangent.w > 0.0 ? 1.0 : -1.0) * GetOddNegativeScale();
							float3 bitangent = crossSign * cross(WorldNormal.xyz, WorldTangent.xyz);
							float3 normalWS = TransformTangentToWorld(Normal, half3x3(WorldTangent.xyz, bitangent, WorldNormal.xyz));
						#elif _NORMAL_DROPOFF_OS
							float3 normalWS = TransformObjectToWorldNormal(Normal);
						#elif _NORMAL_DROPOFF_WS
							float3 normalWS = Normal;
						#endif
					#else
						float3 normalWS = WorldNormal;
					#endif
					outNormalWS = half4(NormalizeNormalPerPixel(normalWS), 0.0);
				#endif

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif
			}
			ENDHLSL
		}

		Pass
		{

			Name "GBuffer"
			Tags { "LightMode"="UniversalGBuffer" }

			Blend SrcAlpha OneMinusSrcAlpha, One OneMinusSrcAlpha
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#pragma multi_compile_fragment _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile _ LOD_FADE_CROSSFADE
			#pragma multi_compile_fog

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1
			#define REQUIRE_OPAQUE_TEXTURE 1

			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BLENDING
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_BOX_PROJECTION
			#pragma multi_compile_fragment _ _REFLECTION_PROBE_ATLAS
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
			#pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
			#pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT
			#pragma multi_compile_fragment _ _RENDER_PASS_ENABLED

			#pragma multi_compile _ LIGHTMAP_SHADOW_MIXING
			#pragma multi_compile _ _MIXED_LIGHTING_SUBTRACTIVE
			#pragma multi_compile _ SHADOWS_SHADOWMASK
			#pragma multi_compile _ DIRLIGHTMAP_COMBINED
			#pragma multi_compile _ USE_LEGACY_LIGHTMAPS
			#pragma multi_compile _ LIGHTMAP_ON
			#pragma multi_compile _ DYNAMICLIGHTMAP_ON

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_GBUFFER

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ProbeVolumeVariants.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Shadows.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#if defined(UNITY_INSTANCING_ENABLED) && defined(_TERRAIN_INSTANCED_PERPIXEL_NORMAL)
				#define ENABLE_TERRAIN_PERPIXEL_NORMAL
			#endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float4 lightmapUVOrVertexSH : TEXCOORD1;
					half4 fogFactorAndVertexLight : TEXCOORD2;
				float4 tSpace0 : TEXCOORD3;
				float4 tSpace1 : TEXCOORD4;
				float4 tSpace2 : TEXCOORD5;
				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
				float4 shadowCoord : TEXCOORD6;
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
				float2 dynamicLightmapUV : TEXCOORD7;
				#endif
				#if defined(USE_APV_PROBE_OCCLUSION)
					float4 probeOcclusion : TEXCOORD8;
				#endif
				float4 effectTexcoord9 : TEXCOORD9;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);
			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/GBufferOutput.hlsl"

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			inline float4 ComputeBKGrabScreenPos( float4 pos )
			{
				#if UNITY_UV_STARTS_AT_TOP
				float scale = -1.0;
				#else
				float scale = 1.0;
				#endif
				float4 o = pos;
				o.y = pos.w * 0.5f;
				o.y = ( pos.y - o.y ) * _ProjectionParams.x * scale + o.y;
				return o;
			}

					float2 voronoihash110( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi110( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash110( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			float2 UnStereo( float2 UV )
			{
				#if UNITY_SINGLE_PASS_STEREO
				float4 scaleOffset = unity_StereoScaleOffset[ unity_StereoEyeIndex ];
				UV.xy = (UV.xy - scaleOffset.zw) / scaleOffset.xy;
				#endif
				return UV;
			}

			float3 InvertDepthDirURP75_g1( float3 In )
			{
				float3 result = In;
				result *= float3(1,1,-1);
				return result;
			}

					float2 voronoihash129( float2 p )
					{

						p = float2( dot( p, float2( 127.1, 311.7 ) ), dot( p, float2( 269.5, 183.3 ) ) );
						return frac( sin( p ) *43758.5453);
					}

					float voronoi129( float2 v, float time, inout float2 id, inout float2 mr, float smoothness, inout float2 smoothId )
					{
						float2 n = floor( v );
						float2 f = frac( v );
						float F1 = 8.0;
						float F2 = 8.0; float2 mg = 0;
						for ( int j = -1; j <= 1; j++ )
						{
							for ( int i = -1; i <= 1; i++ )
						 	{
						 		float2 g = float2( i, j );
						 		float2 o = voronoihash129( n + g );
								o = ( sin( time + o * 6.2831 ) * 0.5 + 0.5 ); float2 r = f - g - o;
								float d = 0.5 * dot( r, r );
						 		if( d<F1 ) {
						 			F2 = F1;
						 			F1 = d; mg = g; mr = r; id = o;
						 		} else if( d<F2 ) {
						 			F2 = d;

						 		}
						 	}
						}
						return F1;
					}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord9.x = eyeDepth;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.yzw = 0;
					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );
				VertexNormalInputs normalInput = GetVertexNormalInputs( input.normalOS, input.tangentOS );

				output.tSpace0 = float4( normalInput.normalWS, vertexInput.positionWS.x);
				output.tSpace1 = float4( normalInput.tangentWS, vertexInput.positionWS.y);
				output.tSpace2 = float4( normalInput.bitangentWS, vertexInput.positionWS.z);

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV(input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy);
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				OUTPUT_SH4( vertexInput.positionWS, normalInput.normalWS.xyz, GetWorldSpaceNormalizeViewDir( vertexInput.positionWS ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					output.lightmapUVOrVertexSH.zw = input.texcoord.xy;
					output.lightmapUVOrVertexSH.xy = input.texcoord.xy * unity_LightmapST.xy + unity_LightmapST.zw;
				#endif

					output.fogFactorAndVertexLight = 0;
					#if !defined(_FOG_FRAGMENT)
						// @diogo: no fog applied in GBuffer
					#endif
					#ifdef _ADDITIONAL_LIGHTS_VERTEX
						half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );
						output.fogFactorAndVertexLight.yzw = vertexLight;
					#endif

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					output.shadowCoord = GetShadowCoord( vertexInput );
				#endif

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			GBufferFragOutput frag ( PackedVaryings input
								 )
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(input);

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float2 sampleCoords = (input.lightmapUVOrVertexSH.zw / _TerrainHeightmapRecipSize.zw + 0.5f) * _TerrainHeightmapRecipSize.xy;
					float3 WorldNormal = TransformObjectToWorldNormal(normalize(SAMPLE_TEXTURE2D(_TerrainNormalmapTexture, sampler_TerrainNormalmapTexture, sampleCoords).rgb * 2 - 1));
					float3 WorldTangent = -cross(GetObjectToWorldMatrix()._13_23_33, WorldNormal);
					float3 WorldBiTangent = cross(WorldNormal, -WorldTangent);
				#else
					float3 WorldNormal = normalize( input.tSpace0.xyz );
					float3 WorldTangent = input.tSpace1.xyz;
					float3 WorldBiTangent = input.tSpace2.xyz;
				#endif

				float3 WorldPosition = float3(input.tSpace0.w,input.tSpace1.w,input.tSpace2.w);
				float3 WorldViewDirection = GetWorldSpaceNormalizeViewDir( WorldPosition );
				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 NormalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					ShadowCoords = input.shadowCoord;
				#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
					ShadowCoords = TransformWorldToShadowCoord( WorldPosition );
				#else
					ShadowCoords = float4(0, 0, 0, 0);
				#endif

				WorldViewDirection = SafeNormalize( WorldViewDirection );

				float temp_output_368_0 = abs( WorldViewDirection.y );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float screenDepth230 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth230 = abs( ( screenDepth230 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( _FoamDistance * 0.1 ) ) );
				float screenDepth4 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth4 = abs( ( screenDepth4 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _FoamDistance ) );
				float temp_output_6_0 = ( 1.0 - ( temp_output_368_0 * distanceDepth4 ) );
				float temp_output_215_0 = ( _FoamSpeed / 100.0 );
				float2 temp_cast_0 = (temp_output_215_0).xx;
				float4 appendResult31 = (float4(WorldPosition.x , WorldPosition.z , 0.0 , 0.0));
				float4 WorldSpace32 = appendResult31;
				float4 temp_output_225_0 = ( WorldSpace32 * ( _FoamScale / 100.0 ) );
				float2 panner213 = ( 1.0 * _Time.y * temp_cast_0 + temp_output_225_0.xy);
				float2 temp_cast_2 = (temp_output_215_0).xx;
				float2 panner254 = ( 1.0 * _Time.y * temp_cast_2 + ( 1.0 - temp_output_225_0 ).xy);
				float clampResult9 = clamp( ( temp_output_377_0 * ( ( ( 1.0 - ( temp_output_368_0 * distanceDepth230 ) ) + ( temp_output_6_0 * pow( ( temp_output_6_0 * ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) ) , ( 1.0 - 0.5 ) ) ) ) * _FoamPower ) ) , 0.0 , 1.0 );
				float Edges62 = clampResult9;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( ScreenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float screenDepth95 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth95 = abs( ( screenDepth95 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _Depth ) );
				float3 temp_cast_4 = (( 1.0 - saturate( ( distanceDepth95 * abs( WorldViewDirection.y ) ) ) )).xxx;
				float3 temp_cast_5 = (( 1.0 - saturate( ( distanceDepth95 * abs( WorldViewDirection.y ) ) ) )).xxx;
				float3 gammaToLinear330 = FastSRGBToLinear( temp_cast_5 );
				float Depth98 = gammaToLinear330.x;
				float clampResult391 = clamp( Depth98 , 0.0 , 1.0 );
				float saferPower393 = abs( ( 1.0 - clampResult391 ) );
				float2 appendResult337 = (float2(_NormalDirection.x , _NormalDirection.y));
				float temp_output_106_0 = ( _NormalSpeed / 100.0 );
				float4 temp_output_68_0 = ( ( WorldSpace32 / 100.0 ) * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * ( appendResult337 * temp_output_106_0 ) + temp_output_68_0.xy);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(_NormalDirection.z , _NormalDirection.w));
				float2 panner73 = ( 1.0 * _Time.y * ( appendResult338 * ( temp_output_106_0 * 2.0 ) ) + ( temp_output_68_0 * ( _NormalScale * 1.2 ) ).xy);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float3 Normals81 = BlendNormal( unpack65 , unpack66 );
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( ( _RefractionPower * pow( saferPower393 , 2.0 ) ) / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float mulTime27 = _TimeParameters.x * _CausticsSpeed;
				float time110 = ( mulTime27 * 1.0 );
				float2 voronoiSmoothId110 = 0;
				float2 UV22_g3 = effectPositionSSNorm.xy;
				float2 localUnStereo22_g3 = UnStereo( UV22_g3 );
				float2 break64_g1 = localUnStereo22_g3;
				float depth01_69_g1 = SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy );
				#ifdef UNITY_REVERSED_Z
				float staticSwitch38_g1 = ( 1.0 - depth01_69_g1 );
				#else
				float staticSwitch38_g1 = depth01_69_g1;
				#endif
				float3 appendResult39_g1 = (float3(break64_g1.x , break64_g1.y , staticSwitch38_g1));
				float4 appendResult42_g1 = (float4((appendResult39_g1*2.0 + -1.0) , 1.0));
				float4 temp_output_43_0_g1 = mul( unity_CameraInvProjection, appendResult42_g1 );
				float3 temp_output_46_0_g1 = ( (temp_output_43_0_g1).xyz / (temp_output_43_0_g1).w );
				float3 In75_g1 = temp_output_46_0_g1;
				float3 localInvertDepthDirURP75_g1 = InvertDepthDirURP75_g1( In75_g1 );
				float4 appendResult49_g1 = (float4(localInvertDepthDirURP75_g1 , 1.0));
				float4 temp_output_348_0 = mul( unity_CameraToWorld, appendResult49_g1 );
				float2 appendResult353 = (float2(_MainLightPosition.xyz.x , _MainLightPosition.xyz.z));
				float3 worldToObj350 = mul( GetWorldToObjectMatrix(), float4( temp_output_348_0.xyz, 1 ) ).xyz;
				float2 temp_output_355_0 = ( (temp_output_348_0).xz + ( appendResult353 * -worldToObj350.y * _CausticsOffset ) );
				float2 coords110 = temp_output_355_0 * ( _CausticsScale * 0.5 );
				float2 id110 = 0;
				float2 uv110 = 0;
				float voroi110 = voronoi110( coords110, time110, id110, uv110, 0, voronoiSmoothId110 );
				float time129 = mulTime27;
				float2 voronoiSmoothId129 = 0;
				float2 coords129 = temp_output_355_0 * _CausticsScale;
				float2 id129 = 0;
				float2 uv129 = 0;
				float voroi129 = voronoi129( coords129, time129, id129, uv129, 0, voronoiSmoothId129 );
				float Caustics47 = saturate( ( voroi110 + voroi129 ) );
				float clampResult56 = clamp( Caustics47 , 0.0 , 1.0 );
				float4 lerpResult52 = lerp( _ShallowColor , _CausticsColor , clampResult56);
				float4 lerpResult326 = lerp( lerpResult52 , _DepthColor , ( 1.0 - Depth98 ));
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = lerpResult326;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 Albedo58 = ( saturate( lerpBlendMode173 ));
				float4 lerpResult100 = lerp( Albedo58 , Refraction60 , Depth98);
				float4 clampResult109 = clamp( ( Edges62 + lerpResult100 ) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );

				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord9.x;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float3 BaseColor = clampResult109.rgb;
				float3 Normal = Normals81;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = _MetallicPower;
				float Smoothness = _SmoothnessPower;
				float Occlusion = 1;
				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;
				float3 BakedGI = 0;
				float3 RefractionColor = 1;
				float RefractionIndex = 1;
				float3 Transmission = 1;
				float3 Translucency = 1;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				InputData inputData = (InputData)0;
				inputData.positionWS = WorldPosition;
				inputData.positionCS = input.positionCS;
				inputData.shadowCoord = ShadowCoords;

				#ifdef _NORMALMAP
					#if _NORMAL_DROPOFF_TS
						inputData.normalWS = TransformTangentToWorld(Normal, half3x3( WorldTangent, WorldBiTangent, WorldNormal ));
					#elif _NORMAL_DROPOFF_OS
						inputData.normalWS = TransformObjectToWorldNormal(Normal);
					#elif _NORMAL_DROPOFF_WS
						inputData.normalWS = Normal;
					#endif
				#else
					inputData.normalWS = WorldNormal;
				#endif

				inputData.normalWS = NormalizeNormalPerPixel(inputData.normalWS);
				inputData.viewDirectionWS = SafeNormalize( WorldViewDirection );

					// @diogo: no fog applied in GBuffer
				#ifdef _ADDITIONAL_LIGHTS_VERTEX
					inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;
				#endif

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					float3 SH = SampleSH(inputData.normalWS.xyz);
				#else
					float3 SH = input.lightmapUVOrVertexSH.xyz;
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, input.dynamicLightmapUV.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#elif !defined(LIGHTMAP_ON) && (defined(PROBE_VOLUMES_L1) || defined(PROBE_VOLUMES_L2))
					inputData.bakedGI = SAMPLE_GI( SH, GetAbsolutePositionWS(inputData.positionWS),
						inputData.normalWS,
						inputData.viewDirectionWS,
						input.positionCS.xy,
						input.probeOcclusion,
						inputData.shadowMask );
				#else
					inputData.bakedGI = SAMPLE_GI(input.lightmapUVOrVertexSH.xy, SH, inputData.normalWS);
					inputData.shadowMask = SAMPLE_SHADOWMASK(input.lightmapUVOrVertexSH.xy);
				#endif

				inputData.normalizedScreenSpaceUV = NormalizedScreenSpaceUV;

				#if defined(DEBUG_DISPLAY)
					#if defined(DYNAMICLIGHTMAP_ON)
						inputData.dynamicLightmapUV = input.dynamicLightmapUV.xy;
						#endif
					#if defined(LIGHTMAP_ON)
						inputData.staticLightmapUV = input.lightmapUVOrVertexSH.xy;
					#else
						inputData.vertexSH = SH;
					#endif
					#if defined(USE_APV_PROBE_OCCLUSION)
						inputData.probeOcclusion = input.probeOcclusion;
					#endif
				#endif

				#ifdef _DBUFFER
					ApplyDecal(input.positionCS,
						BaseColor,
						Specular,
						inputData.normalWS,
						Metallic,
						Occlusion,
						Smoothness);
				#endif

				BRDFData brdfData;
				InitializeBRDFData
				(BaseColor, Metallic, Specular, Smoothness, Alpha, brdfData);

				Light mainLight = GetMainLight(inputData.shadowCoord, inputData.positionWS, inputData.shadowMask);
				half4 color;
				MixRealtimeAndBakedGI(mainLight, inputData.normalWS, inputData.bakedGI, inputData.shadowMask);
				color.rgb = GlobalIllumination(brdfData, inputData.bakedGI, Occlusion, inputData.positionWS, inputData.normalWS, inputData.viewDirectionWS);
				color.a = Alpha;

				return PackGBuffersBRDFData(brdfData, inputData, Smoothness, Emission + color.rgb, Occlusion);
			}

			ENDHLSL
		}

		Pass
		{

			Name "SceneSelectionPass"
			Tags { "LightMode"="SceneSelectionPass" }

			Cull Off
			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

			#define SCENESELECTIONPASS 1

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			struct SurfaceDescription
			{
				float Alpha;
				float AlphaClipThreshold;
			};

			PackedVaryings VertexFunction(Attributes input  )
			{
				PackedVaryings output;
				ZERO_INITIALIZE(PackedVaryings, output);

				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				output.effectTexcoord.xyz = effectPositionWS;
				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord1 = screenPos;
				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord.w = eyeDepth;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_Target
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				float3 effectPositionWS = input.effectTexcoord.xyz;
				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - effectPositionWS );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 screenPos = input.effectTexcoord1;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord.w;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				surfaceDescription.Alpha = Opacity263;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
					clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = 0;

				#ifdef SCENESELECTIONPASS
					outColor = half4(_ObjectId, _PassValue, 1.0, 1.0);
				#elif defined(SCENEPICKINGPASS)
					outColor = _SelectionID;
				#endif

				return outColor;
			}

			ENDHLSL
		}

		Pass
		{

			Name "ScenePickingPass"
			Tags { "LightMode"="Picking" }

			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

		    #define SCENEPICKINGPASS 1

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			struct SurfaceDescription
			{
				float Alpha;
				float AlphaClipThreshold;
			};

			PackedVaryings VertexFunction(Attributes input  )
			{
				PackedVaryings output;
				ZERO_INITIALIZE(PackedVaryings, output);

				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.normalOS * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				output.effectTexcoord.xyz = effectPositionWS;
				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord1 = screenPos;
				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord.w = eyeDepth;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );
				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_Target
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				float3 effectPositionWS = input.effectTexcoord.xyz;
				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - effectPositionWS );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 screenPos = input.effectTexcoord1;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord.w;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				surfaceDescription.Alpha = Opacity263;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
						clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = 0;

				#ifdef SCENESELECTIONPASS
					outColor = half4(_ObjectId, _PassValue, 1.0, 1.0);
				#elif defined(SCENEPICKINGPASS)
					outColor = _SelectionID;
				#endif

				return outColor;
			}

			ENDHLSL
		}

		Pass
		{

			Name "MotionVectors"
			Tags { "LightMode"="MotionVectors" }

			ColorMask RG

			HLSLPROGRAM

			#pragma multi_compile _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _SURFACE_TYPE_TRANSPARENT 1
			#define _NORMALMAP 1

			#define REQUIRE_DEPTH_TEXTURE 1

			#pragma vertex vert
			#pragma fragment frag

            #define SHADERPASS SHADERPASS_MOTION_VECTORS

            #include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Input.hlsl"
		    #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
            #include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/DebugMipmapStreamingMacros.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
				#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
			#endif

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MotionVectorsCommon.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 positionOld : TEXCOORD4;
				#if _ADD_PRECOMPUTED_VELOCITY
					float3 alembicMotionVector : TEXCOORD5;
				#endif
				float3 effectNormal : NORMAL;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 positionCSNoJitter : TEXCOORD0;
				float4 previousPositionCSNoJitter : TEXCOORD1;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _NormalDirection;
			float4 _DepthColor;
			float4 _CausticsColor;
			float4 _ShallowColor;
			float _SmoothnessPower;
			float _MetallicPower;
			float _CausticsOffset;
			float _CausticsSpeed;
			float _CausticsScale;
			float _NormalPower;
			float _NormalScale;
			float _NormalSpeed;
			float _DistanceFade;
			float _DistanceMin;
			float _RefractionPower;
			float _FoamPower;
			float _FoamScale;
			float _FoamSpeed;
			float _FoamDistance;
			float _EdgesFade;
			float _WavesHeight;
			float _WavesScale;
			float _WavesSpeed;
			float _DistanceMax;
			float _TesselationPower;
			float _Depth;
			float _DistanceFadeOffset;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float3 mod2D289( float3 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float2 mod2D289( float2 x ) { return x - floor( x * ( 1.0 / 289.0 ) ) * 289.0; }
			float3 permute( float3 x ) { return mod2D289( ( ( x * 34.0 ) + 1.0 ) * x ); }
			float snoise( float2 v )
			{
				const float4 C = float4( 0.211324865405187, 0.366025403784439, -0.577350269189626, 0.024390243902439 );
				float2 i = floor( v + dot( v, C.yy ) );
				float2 x0 = v - i + dot( i, C.xx );
				float2 i1;
				i1 = ( x0.x > x0.y ) ? float2( 1.0, 0.0 ) : float2( 0.0, 1.0 );
				float4 x12 = x0.xyxy + C.xxzz;
				x12.xy -= i1;
				i = mod2D289( i );
				float3 p = permute( permute( i.y + float3( 0.0, i1.y, 1.0 ) ) + i.x + float3( 0.0, i1.x, 1.0 ) );
				float3 m = max( 0.5 - float3( dot( x0, x0 ), dot( x12.xy, x12.xy ), dot( x12.zw, x12.zw ) ), 0.0 );
				m = m * m;
				m = m * m;
				float3 x = 2.0 * frac( p * C.www ) - 1.0;
				float3 h = abs( x ) - 0.5;
				float3 ox = floor( x + 0.5 );
				float3 a0 = x - ox;
				m *= 1.79284291400159 - 0.85373472095314 * ( a0 * a0 + h * h );
				float3 g;
				g.x = a0.x * x0.x + h.x * x0.y;
				g.yz = a0.yz * x12.xz + h.yz * x12.yw;
				return 130.0 * dot( m, g );
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float2 appendResult195 = (float2(_WavesSpeed , _WavesSpeed));
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				float2 appendResult194 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner196 = ( 1.0 * _Time.y * appendResult195 + appendResult194);
				float simplePerlin2D199 = snoise( panner196*( _WavesScale / 100.0 ) );
				simplePerlin2D199 = simplePerlin2D199*0.5 + 0.5;
				float3 worldToObjDir273 = mul( GetWorldToObjectMatrix(), float4( ( input.effectNormal * ( simplePerlin2D199 * _WavesHeight ) ), 0.0 ) ).xyz;
				float3 WavesHeight49 = worldToObjDir273;

				output.effectTexcoord2.xyz = effectPositionWS;
				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord3 = screenPos;
				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord2.w = eyeDepth;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = WavesHeight49;

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				#if defined(APLICATION_SPACE_WARP_MOTION)
					// We do not need jittered position in ASW
					output.positionCSNoJitter = mul(_NonJitteredViewProjMatrix, mul(UNITY_MATRIX_M, input.positionOS));;
					output.positionCS = output.positionCSNoJitter;
				#else
					// Jittered. Match the frame.
					output.positionCS = vertexInput.positionCS;
					output.positionCSNoJitter = mul( _NonJitteredViewProjMatrix, mul( UNITY_MATRIX_M, input.positionOS));
				#endif

				float4 prevPos = ( unity_MotionVectorsParams.x == 1 ) ? float4( input.positionOld, 1 ) : input.positionOS;

				#if _ADD_PRECOMPUTED_VELOCITY
					prevPos = prevPos - float4(input.alembicMotionVector, 0);
				#endif

				output.previousPositionCSNoJitter = mul( _PrevViewProjMatrix, mul( UNITY_PREV_MATRIX_M, prevPos ) );
				// removed in ObjectMotionVectors.hlsl found in unity 6000.0.23 and higher
				//ApplyMotionVectorZBias( output.positionCS );
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input  ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float3 effectPositionWS = input.effectTexcoord2.xyz;
				float3 effectViewVectorWS = ( _WorldSpaceCameraPos.xyz - effectPositionWS );
				float3 effectViewDirWS = normalize( effectViewVectorWS );
				float temp_output_368_0 = abs( effectViewDirWS.y );
				float4 screenPos = input.effectTexcoord3;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth241 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth241 = abs( ( screenDepth241 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( _EdgesFade ) );
				float temp_output_377_0 = ( temp_output_368_0 * distanceDepth241 );
				float clampResult249 = clamp( temp_output_377_0 , 0.0 , 1.0 );
				float eyeDepth = input.effectTexcoord2.w;
				float cameraDepthFade293 = (( eyeDepth -_ProjectionParams.y - _DistanceFadeOffset ) / _DistanceFade);
				float Opacity263 = ( clampResult249 * saturate( ( 1.0 - ( temp_output_368_0 * cameraDepthFade293 ) ) ) );

				float Alpha = Opacity263;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(APLICATION_SPACE_WARP_MOTION)
					return float4( CalcAswNdcMotionVectorFromCsPositions( input.positionCSNoJitter, input.previousPositionCSNoJitter ), 1 );
				#else
					return float4( CalcNdcMotionVectorFromCsPositions( input.positionCSNoJitter, input.previousPositionCSNoJitter ), 0, 0 );
				#endif
			}
			ENDHLSL
		}

	}
	Fallback Off
}
