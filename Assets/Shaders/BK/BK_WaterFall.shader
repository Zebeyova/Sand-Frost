// Standalone Universal Render Pipeline shader.
Shader "BK/WaterFall"
{
	Properties
	{
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[Space(10)][Header(Main Parameters)][Space(10)]_NormalMap("Normal Map", 2D) = "bump" {}
		_NormalPower("Normal Power", Range( 0 , 1)) = 1
		_RefractionPower("Refraction Power", Range( 0 , 5)) = 1
		_NormalScale("Normal Scale", Float) = 1
		_NormalSpeed("Normal Speed", Float) = 1
		[Space(10)][Header(Foam)][Space(10)]_FoamMask("Foam Mask", 2D) = "white" {}
		_FoamNormal("Foam Normal Map", 2D) = "bump" {}
		_DepthColor("Depth Color (RGBA)", Color) = (0,0.6810271,0.6886792,1)
		_FoamPower("Foam Power", Range( 0 , 1)) = 0
		_DepthColor1("Foam Color", Color) = (0,0.6810271,0.6886792,1)
		_FoamScale("Foam Scale", Float) = 1
		_FoamSpeed("Foam Speed", Float) = 1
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

		Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" "UniversalMaterialType"="Lit" }

		Cull Back
		ZWrite On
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

			Blend One Zero, One Zero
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

			#define _NORMALMAP 1

			#define REQUIRE_OPAQUE_TEXTURE 1
			#define REQUIRE_DEPTH_TEXTURE 1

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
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
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
			TEXTURE2D(_FoamNormal); SAMPLER(sampler_FoamNormal);
			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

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

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				output.effectTexcoord9.xy = input.texcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.zw = 0;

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

				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( ScreenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float temp_output_350_0 = ( _NormalSpeed / 10.0 );
				float2 appendResult337 = (float2(0.02 , temp_output_350_0));
				float2 texCoord343 = input.effectTexcoord9.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_386_0 = ( UV32 * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * appendResult337 + temp_output_386_0);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(-0.02 , ( temp_output_350_0 * 0.7 )));
				float2 panner73 = ( 1.0 * _Time.y * appendResult338 + temp_output_386_0);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_FoamNormal, sampler_FoamNormal, panner213 ), _NormalPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_NormalPower) );
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );
				float3 lerpResult237 = lerp( BlendNormal( unpack65 , unpack66 ) , unpack239 , Foam62);
				float3 Normals81 = lerpResult237;
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( _RefractionPower / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = _DepthColor;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 lerpResult375 = lerp( ( saturate( lerpBlendMode173 )) , _DepthColor1 , Foam62);
				float4 Albedo58 = lerpResult375;

				float3 BaseColor = Albedo58.rgb;
				float3 Normal = Normals81;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = _MetallicPower;
				float Smoothness = _SmoothnessPower;
				float Occlusion = 1;
				float Alpha = 1;
				float AlphaClipThreshold = Foam62;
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
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float4 effectColor : COLOR;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

			float3 _LightDirection;
			float3 _LightPosition;

			PackedVaryings VertexFunction( Attributes input )
			{
				PackedVaryings output;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				output.effectColor = input.effectColor;
				output.effectTexcoord3.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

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

				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 texCoord343 = input.effectTexcoord3.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );

				float Alpha = 1;
				float AlphaClipThreshold = Foam62;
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
			ColorMask 0
			AlphaToMask Off

			HLSLPROGRAM

			#pragma multi_compile _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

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
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float4 effectColor : COLOR;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				output.effectColor = input.effectColor;
				output.effectTexcoord3.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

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

				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 texCoord343 = input.effectTexcoord3.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );

				float Alpha = 1;
				float AlphaClipThreshold = Foam62;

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

			#define _NORMALMAP 1

			#define REQUIRE_OPAQUE_TEXTURE 1
			#define REQUIRE_DEPTH_TEXTURE 1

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 texcoord0 : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				#ifdef EDITOR_VISUALIZATION
					float4 VizUV : TEXCOORD2;
					float4 LightCoord : TEXCOORD3;
				#endif
				float4 effectTexcoord4 : TEXCOORD4;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
			TEXTURE2D(_FoamNormal); SAMPLER(sampler_FoamNormal);
			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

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

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord4 = screenPos;

				output.effectTexcoord5.xy = input.texcoord0.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.zw = 0;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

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

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 screenPos = input.effectTexcoord4;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( screenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float temp_output_350_0 = ( _NormalSpeed / 10.0 );
				float2 appendResult337 = (float2(0.02 , temp_output_350_0));
				float2 texCoord343 = input.effectTexcoord5.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_386_0 = ( UV32 * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * appendResult337 + temp_output_386_0);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(-0.02 , ( temp_output_350_0 * 0.7 )));
				float2 panner73 = ( 1.0 * _Time.y * appendResult338 + temp_output_386_0);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_FoamNormal, sampler_FoamNormal, panner213 ), _NormalPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_NormalPower) );
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );
				float3 lerpResult237 = lerp( BlendNormal( unpack65 , unpack66 ) , unpack239 , Foam62);
				float3 Normals81 = lerpResult237;
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( _RefractionPower / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = _DepthColor;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 lerpResult375 = lerp( ( saturate( lerpBlendMode173 )) , _DepthColor1 , Foam62);
				float4 Albedo58 = lerpResult375;

				float3 BaseColor = Albedo58.rgb;
				float3 Emission = 0;
				float Alpha = 1;
				float AlphaClipThreshold = Foam62;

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

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#pragma multi_compile_fragment _ALPHATEST_ON
			#define _NORMAL_DROPOFF_TS 1

			#define _NORMALMAP 1

			#define REQUIRE_OPAQUE_TEXTURE 1
			#define REQUIRE_DEPTH_TEXTURE 1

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
			TEXTURE2D(_FoamNormal); SAMPLER(sampler_FoamNormal);
			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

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

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_TRANSFER_INSTANCE_ID( input, output );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord2 = screenPos;

				output.effectTexcoord3.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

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

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 screenPos = input.effectTexcoord2;
				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( screenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float temp_output_350_0 = ( _NormalSpeed / 10.0 );
				float2 appendResult337 = (float2(0.02 , temp_output_350_0));
				float2 texCoord343 = input.effectTexcoord3.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_386_0 = ( UV32 * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * appendResult337 + temp_output_386_0);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(-0.02 , ( temp_output_350_0 * 0.7 )));
				float2 panner73 = ( 1.0 * _Time.y * appendResult338 + temp_output_386_0);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_FoamNormal, sampler_FoamNormal, panner213 ), _NormalPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_NormalPower) );
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );
				float3 lerpResult237 = lerp( BlendNormal( unpack65 , unpack66 ) , unpack239 , Foam62);
				float3 Normals81 = lerpResult237;
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( _RefractionPower / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = _DepthColor;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 lerpResult375 = lerp( ( saturate( lerpBlendMode173 )) , _DepthColor1 , Foam62);
				float4 Albedo58 = lerpResult375;

				float3 BaseColor = Albedo58.rgb;
				float Alpha = 1;
				float AlphaClipThreshold = Foam62;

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
				float4 effectTexcoord : TEXCOORD0;
				float4 effectColor : COLOR;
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
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
			TEXTURE2D(_FoamNormal); SAMPLER(sampler_FoamNormal);
			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				output.effectTexcoord5.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.zw = 0;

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

				float temp_output_350_0 = ( _NormalSpeed / 10.0 );
				float2 appendResult337 = (float2(0.02 , temp_output_350_0));
				float2 texCoord343 = input.effectTexcoord5.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_386_0 = ( UV32 * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * appendResult337 + temp_output_386_0);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(-0.02 , ( temp_output_350_0 * 0.7 )));
				float2 panner73 = ( 1.0 * _Time.y * appendResult338 + temp_output_386_0);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_FoamNormal, sampler_FoamNormal, panner213 ), _NormalPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_NormalPower) );
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );
				float3 lerpResult237 = lerp( BlendNormal( unpack65 , unpack66 ) , unpack239 , Foam62);
				float3 Normals81 = lerpResult237;

				float3 Normal = Normals81;
				float Alpha = 1;
				float AlphaClipThreshold = Foam62;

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

			Blend One Zero, One Zero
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

			#define _NORMALMAP 1

			#define REQUIRE_OPAQUE_TEXTURE 1
			#define REQUIRE_DEPTH_TEXTURE 1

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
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
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_NormalMap); SAMPLER(sampler_NormalMap);
			TEXTURE2D(_FoamNormal); SAMPLER(sampler_FoamNormal);
			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/GBufferOutput.hlsl"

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

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				output.effectTexcoord9.xy = input.texcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.zw = 0;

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

				float4 effectGrabScreenPos = ComputeBKGrabScreenPos( ScreenPos );
				float4 effectGrabScreenPosNorm = effectGrabScreenPos / effectGrabScreenPos.w;
				float temp_output_350_0 = ( _NormalSpeed / 10.0 );
				float2 appendResult337 = (float2(0.02 , temp_output_350_0));
				float2 texCoord343 = input.effectTexcoord9.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_386_0 = ( UV32 * _NormalScale );
				float2 panner72 = ( 1.0 * _Time.y * appendResult337 + temp_output_386_0);
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner72 ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float2 appendResult338 = (float2(-0.02 , ( temp_output_350_0 * 0.7 )));
				float2 panner73 = ( 1.0 * _Time.y * appendResult338 + temp_output_386_0);
				float3 unpack66 = UnpackNormalScale( SAMPLE_TEXTURE2D(_NormalMap, sampler_NormalMap, panner73 ), _NormalPower );
				unpack66.z = lerp( 1, unpack66.z, saturate(_NormalPower) );
				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_FoamNormal, sampler_FoamNormal, panner213 ), _NormalPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_NormalPower) );
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 effectPositionSSNorm = ScreenPos / ScreenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );
				float3 lerpResult237 = lerp( BlendNormal( unpack65 , unpack66 ) , unpack239 , Foam62);
				float3 Normals81 = lerpResult237;
				float4 fetchOpaqueVal20 = float4( SHADERGRAPH_SAMPLE_SCENE_COLOR( ( effectGrabScreenPosNorm + float4( ( ( _RefractionPower / 10.0 ) * Normals81 ) , 0.0 ) ).xy.xy ), 1.0 );
				float4 clampResult21 = clamp( fetchOpaqueVal20 , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float4 Refraction60 = clampResult21;
				float4 blendOpSrc173 = Refraction60;
				float4 blendOpDest173 = _DepthColor;
				float4 lerpBlendMode173 = lerp(blendOpDest173,(( blendOpDest173 > 0.5 ) ? ( 1.0 - 2.0 * ( 1.0 - blendOpDest173 ) * ( 1.0 - blendOpSrc173 ) ) : ( 2.0 * blendOpDest173 * blendOpSrc173 ) ),( 1.0 - _DepthColor.a ));
				float4 lerpResult375 = lerp( ( saturate( lerpBlendMode173 )) , _DepthColor1 , Foam62);
				float4 Albedo58 = lerpResult375;

				float3 BaseColor = Albedo58.rgb;
				float3 Normal = Normals81;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = _MetallicPower;
				float Smoothness = _SmoothnessPower;
				float Occlusion = 1;
				float Alpha = 1;
				float AlphaClipThreshold = Foam62;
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
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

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

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord1 = screenPos;

				output.effectColor = input.effectColor;
				output.effectTexcoord.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;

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

				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 texCoord343 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 screenPos = input.effectTexcoord1;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );

				surfaceDescription.Alpha = 1;
				surfaceDescription.AlphaClipThreshold = Foam62;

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
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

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

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord1 = screenPos;

				output.effectColor = input.effectColor;
				output.effectTexcoord.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;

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

				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 texCoord343 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 screenPos = input.effectTexcoord1;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );

				surfaceDescription.Alpha = 1;
				surfaceDescription.AlphaClipThreshold = Foam62;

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
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 positionCSNoJitter : TEXCOORD0;
				float4 previousPositionCSNoJitter : TEXCOORD1;
				float4 effectColor : COLOR;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DepthColor;
			float4 _DepthColor1;
			float _RefractionPower;
			float _NormalSpeed;
			float _NormalScale;
			float _NormalPower;
			float _FoamSpeed;
			float _FoamScale;
			float _FoamPower;
			float _MetallicPower;
			float _SmoothnessPower;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_FoamMask); SAMPLER(sampler_FoamMask);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float4 effectPositionCS = TransformObjectToHClip( ( input.positionOS ).xyz );
				float4 screenPos = ComputeScreenPos( effectPositionCS );
				output.effectTexcoord3 = screenPos;

				output.effectColor = input.effectColor;
				output.effectTexcoord2.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;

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

				float temp_output_361_0 = ( _FoamSpeed / 10.0 );
				float2 appendResult363 = (float2(0.02 , temp_output_361_0));
				float2 texCoord343 = input.effectTexcoord2.xy * float2( 1,1 ) + float2( 0,0 );
				float2 UV32 = texCoord343;
				float2 temp_output_345_0 = ( UV32 * _FoamScale );
				float2 panner213 = ( 1.0 * _Time.y * appendResult363 + temp_output_345_0);
				float2 appendResult364 = (float2(-0.02 , ( temp_output_361_0 * 0.7 )));
				float2 panner254 = ( 1.0 * _Time.y * appendResult364 + temp_output_345_0);
				float temp_output_370_0 = ( input.effectColor.r - ( SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner213 ).r * SAMPLE_TEXTURE2D(_FoamMask, sampler_FoamMask, panner254 ).r ) );
				float4 screenPos = input.effectTexcoord3;
				float4 effectPositionSSNorm = screenPos / screenPos.w;
				effectPositionSSNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectPositionSSNorm.z : effectPositionSSNorm.z * 0.5 + 0.5;
				float screenDepth393 = LinearEyeDepth(SHADERGRAPH_SAMPLE_SCENE_DEPTH( effectPositionSSNorm.xy ),_ZBufferParams);
				float distanceDepth393 = abs( ( screenDepth393 - LinearEyeDepth( effectPositionSSNorm.z,_ZBufferParams ) ) / ( ( temp_output_370_0 * 5.0 ) ) );
				float clampResult408 = clamp( ( 1.0 - distanceDepth393 ) , 0.0 , 1.0 );
				float Foam62 = ( 1.0 - step( ( temp_output_370_0 + clampResult408 ) , ( 1.0 - _FoamPower ) ) );

				float Alpha = 1;
				float AlphaClipThreshold = Foam62;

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
