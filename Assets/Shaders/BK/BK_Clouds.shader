// Standalone Universal Render Pipeline shader.
Shader "BK/Clouds"
{
	Properties
	{
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		_ViewDistance("View Distance", Float) = 5000
		_DirectionSpeed("Direction / Speed", Vector) = (20,5,10,-5)
		[Header(Main)][Space(10)]_Noise01("Noise 01", 2D) = "white" {}
		_Tiling01("Tiling", Float) = 0.02
		_Noise01Power("Power", Range( 0 , 1)) = 0.75
		[Space(30)]_Noise02("Noise 02", 2D) = "white" {}
		_Tiling02("Tiling", Float) = 0.03
		_Noise02Power("Power", Range( 0 , 1)) = 0.3
		[Space(10)][Header(Clouds)][Space(10)]_ScatteringColor("Color", Color) = (1,1,1,1)
		_Normal("Normal", 2D) = "bump" {}
		_DistortionPower("Distortion Power", Range( 0 , 0.1)) = 0
		_Coverage("Coverage", Range( 0 , 1)) = 0.3
		_Softness("Softness", Range( 0 , 1)) = 0.25
		[Space(10)][Header(Scattering)][Space(10)]_CloudsColor("Color", Color) = (0.1843137,0.3568628,0.4627451,1)
		[HideInInspector]_cloudsPosition("cloudsPosition", Float) = 1
		_ScatteringPower("Absorption", Range( 0 , 50)) = 10
		[HideInInspector]_cloudsHeight("cloudsHeight", Float) = 1
		[HideInInspector] _texcoord( "", 2D ) = "white" {}

		[HideInInspector] _QueueOffset("_QueueOffset", Float) = 0
        [HideInInspector] _QueueControl("_QueueControl", Float) = -1

        [HideInInspector][NoScaleOffset] unity_Lightmaps("unity_Lightmaps", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_LightmapsInd("unity_LightmapsInd", 2DArray) = "" {}
        [HideInInspector][NoScaleOffset] unity_ShadowMasks("unity_ShadowMasks", 2DArray) = "" {}

		[HideInInspector][ToggleOff] _ReceiveShadows("Receive Shadows", Float) = 1.0
	}

	SubShader
	{
		LOD 0

		Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Transparent" "Queue"="Transparent" "UniversalMaterialType"="Unlit" }

		Cull Off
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
			ZWrite Off
			ZTest LEqual
			Offset 0,0
			ColorMask RGBA

			HLSLPROGRAM

			#define _SURFACE_TYPE_TRANSPARENT 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer

			#pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
			#pragma multi_compile_fragment _ _DBUFFER_MRT1 _DBUFFER_MRT2 _DBUFFER_MRT3
			#pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT

			#pragma multi_compile _ DIRLIGHTMAP_COMBINED
            #pragma multi_compile _ LIGHTMAP_ON
            #pragma multi_compile _ DYNAMICLIGHTMAP_ON
			#pragma multi_compile_fragment _ DEBUG_DISPLAY

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_UNLIT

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
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DBuffer.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Debug/Debugging3D.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/SurfaceData.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 texcoord : TEXCOORD0;
				float4 texcoord1 : TEXCOORD1;
				float4 texcoord2 : TEXCOORD2;

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				#if defined(_ADDITIONAL_LIGHTS_VERTEX)
					half4 fogFactorAndVertexLight : TEXCOORD2;
				#endif
				#if defined(LIGHTMAP_ON)
					float4 lightmapUVOrVertexSH : TEXCOORD4;
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
					float2 dynamicLightmapUV : TEXCOORD5;
				#endif
				float4 effectTexcoord6 : TEXCOORD6;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord6.x = eyeDepth;

				output.effectTexcoord6.yz = input.texcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord6.w = 0;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV(input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy);
				#endif
				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				#if defined(_ADDITIONAL_LIGHTS_VERTEX)
					output.fogFactorAndVertexLight = 0;
					#ifdef _ADDITIONAL_LIGHTS_VERTEX
						half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );
						output.fogFactorAndVertexLight.yzw = vertexLight;
					#endif
				#endif

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				output.positionWS = vertexInput.positionWS;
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

				float3 WorldPosition = input.positionWS;
				float3 WorldViewDirection = GetWorldSpaceNormalizeViewDir( WorldPosition );
				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 NormalizedScreenSpaceUV = GetNormalizedScreenSpaceUV(input.positionCS);

				WorldViewDirection = SafeNormalize( WorldViewDirection );

				float effectLightIntensity = max( max( _MainLightColor.r, _MainLightColor.g ), _MainLightColor.b ) + 1e-7;
				float4 effectLightColor = float4( _MainLightColor.rgb / effectLightIntensity, effectLightIntensity );
				float dotResult109 = dot( WorldViewDirection , -_MainLightPosition.xyz );
				float temp_output_114_0 = pow( saturate( dotResult109 ) , 5.0 );
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - WorldPosition.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float saferPower197 = abs( ( 1 * CloudHeight130 ) );
				float temp_output_197_0 = pow( saferPower197 , _ScatteringPower );
				float4 Scattering119 = ( ( ( effectLightColor * temp_output_114_0 ) + ( temp_output_114_0 * unity_AmbientSky * effectLightColor ) ) * temp_output_197_0 );
				float Lerp223 = temp_output_197_0;
				float4 CloudLighting137 = saturate( ( Scattering119 + ( ( _ScatteringColor * Lerp223 ) + ( unity_FogColor * _CloudsColor ) ) ) );

				float eyeDepth = input.effectTexcoord6.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord6.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float2 appendResult4 = (float2(WorldPosition.x , WorldPosition.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_2 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_4 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_4 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float3 temp_cast_5 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_6 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_5) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_5)) ) , temp_cast_6 );

				float3 BakedAlbedo = 0;
				float3 BakedEmission = 0;
				float3 Color = CloudLighting137.rgb;
				float Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				InputData inputData = (InputData)0;
				inputData.positionWS = WorldPosition;
				inputData.viewDirectionWS = WorldViewDirection;

				#ifdef _ADDITIONAL_LIGHTS_VERTEX
					inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;
				#endif

				inputData.normalizedScreenSpaceUV = NormalizedScreenSpaceUV;

				#if defined(_DBUFFER)
					ApplyDecalToBaseColor(input.positionCS, Color);
				#endif

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif

				return half4( Color, Alpha );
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

			#define _SURFACE_TYPE_TRANSPARENT 1
			#pragma multi_compile_instancing

			#pragma vertex vert
			#pragma fragment frag

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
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
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord3.x = eyeDepth;

				output.effectTexcoord3.yz = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.w = 0;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

					output.positionWS = vertexInput.positionWS;

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input
						 ) : SV_Target
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float eyeDepth = input.effectTexcoord3.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord3.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float2 appendResult4 = (float2(WorldPosition.x , WorldPosition.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_0 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_1 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_3 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - WorldPosition.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float3 temp_cast_4 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_5 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_4) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_4)) ) , temp_cast_5 );

				float Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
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

			Name "SceneSelectionPass"
			Tags { "LightMode"="SceneSelectionPass" }

			Cull Off
			AlphaToMask Off

			HLSLPROGRAM

			#define _SURFACE_TYPE_TRANSPARENT 1

			#pragma vertex vert
			#pragma fragment frag

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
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
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			int _ObjectId;
			int _PassValue;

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

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord.x = eyeDepth;
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				output.effectTexcoord1.xyz = effectPositionWS;

				output.effectTexcoord.yz = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.w = 0;
				output.effectTexcoord1.w = 0;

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

				float eyeDepth = input.effectTexcoord.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float3 effectPositionWS = input.effectTexcoord1.xyz;
				float2 appendResult4 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_0 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_1 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_3 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - effectPositionWS.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float3 temp_cast_4 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_5 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_4) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_4)) ) , temp_cast_5 );

				surfaceDescription.Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
					clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = half4(_ObjectId, _PassValue, 1.0, 1.0);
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

			#define _SURFACE_TYPE_TRANSPARENT 1

			#pragma vertex vert
			#pragma fragment frag

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT

			#define SHADERPASS SHADERPASS_DEPTHONLY

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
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
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			float4 _SelectionID;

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

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord.x = eyeDepth;
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				output.effectTexcoord1.xyz = effectPositionWS;

				output.effectTexcoord.yz = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.w = 0;
				output.effectTexcoord1.w = 0;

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

				float eyeDepth = input.effectTexcoord.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float3 effectPositionWS = input.effectTexcoord1.xyz;
				float2 appendResult4 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_0 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_1 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_3 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - effectPositionWS.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float3 temp_cast_4 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_5 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_4) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_4)) ) , temp_cast_5 );

				surfaceDescription.Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
				surfaceDescription.AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					float alphaClipThreshold = 0.01f;
					#if ALPHA_CLIP_THRESHOLD
						alphaClipThreshold = surfaceDescription.AlphaClipThreshold;
					#endif
					clip(surfaceDescription.Alpha - alphaClipThreshold);
				#endif

				half4 outColor = 0;
				outColor = _SelectionID;

				return outColor;
			}

			ENDHLSL
		}

		Pass
		{

			Name "DepthNormals"
			Tags { "LightMode"="DepthNormalsOnly" }

			ZTest LEqual
			ZWrite On

			HLSLPROGRAM

        	#define _SURFACE_TYPE_TRANSPARENT 1
        	#pragma multi_compile_instancing

        	#pragma multi_compile_fragment _ _GBUFFER_NORMALS_OCT

			#pragma vertex vert
			#pragma fragment frag

			#define ATTRIBUTES_NEED_NORMAL
			#define ATTRIBUTES_NEED_TANGENT
			#define VARYINGS_NEED_NORMAL_WS

			#define SHADERPASS SHADERPASS_DEPTHNORMALSONLY

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/RenderingLayers.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Texture.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/TextureStack.hlsl"
			#include_with_pragmas "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRenderingKeywords.hlsl"
            #include "Packages/com.unity.render-pipelines.core/ShaderLibrary/FoveatedRendering.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

            #if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 positionWS : TEXCOORD1;
				float3 normalWS : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			struct SurfaceDescription
			{
				float Alpha;
				float AlphaClipThreshold;
			};

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output;
				ZERO_INITIALIZE(PackedVaryings, output);

				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord3.x = eyeDepth;

				output.effectTexcoord3.yz = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.w = 0;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				output.positionWS = vertexInput.positionWS;
				output.normalWS = TransformObjectToWorldNormal( input.normalOS );
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			void frag(PackedVaryings input
						, out half4 outNormalWS : SV_Target0
						#ifdef _WRITE_RENDERING_LAYERS
						, out uint outRenderingLayers : SV_Target1
						#endif
						 )
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );
				float3 WorldPosition = input.positionWS;
				float3 WorldNormal = input.normalWS;
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float eyeDepth = input.effectTexcoord3.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord3.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float2 appendResult4 = (float2(WorldPosition.x , WorldPosition.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_0 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_1 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_3 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - WorldPosition.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float3 temp_cast_4 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_5 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_4) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_4)) ) , temp_cast_5 );

				float Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#if defined(LOD_FADE_CROSSFADE)
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(_GBUFFER_NORMALS_OCT)
					float3 normalWS = normalize(input.normalWS);
					float2 octNormalWS = PackNormalOctQuadEncode(normalWS);
					float2 remappedOctNormalWS = saturate(octNormalWS * 0.5 + 0.5);
					half3 packedNormalWS = PackFloat2To888(remappedOctNormalWS);
					outNormalWS = half4(packedNormalWS, 0.0);
				#else
					float3 normalWS = input.normalWS;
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

			Name "MotionVectors"
			Tags { "LightMode"="MotionVectors" }

			ColorMask RG

			HLSLPROGRAM

			#define _SURFACE_TYPE_TRANSPARENT 1
			#pragma multi_compile_instancing

			#pragma vertex vert
			#pragma fragment frag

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
		    #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"
		    #include "Packages/com.unity.render-pipelines.universal/Editor/ShaderGraph/Includes/ShaderPass.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
				#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
			#endif

			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/MotionVectorsCommon.hlsl"

			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Common.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 positionOld : TEXCOORD4;
				#if _ADD_PRECOMPUTED_VELOCITY
					float3 alembicMotionVector : TEXCOORD5;
				#endif
				float4 effectTexcoord : TEXCOORD0;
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
			float4 _ScatteringColor;
			float4 _CloudsColor;
			float4 _Normal_ST;
			float4 _DirectionSpeed;
			float _cloudsPosition;
			float _cloudsHeight;
			float _Coverage;
			float _ScatteringPower;
			float _ViewDistance;
			float _DistortionPower;
			float _Tiling02;
			float _Tiling01;
			float _Noise01Power;
			float _Noise02Power;
			float _Softness;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			TEXTURE2D(_Noise02); SAMPLER(sampler_Noise02);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Noise01); SAMPLER(sampler_Noise01);

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float3 objectToViewPos = TransformWorldToView( TransformObjectToWorld( input.positionOS.xyz ) );
				float eyeDepth = -objectToViewPos.z;
				output.effectTexcoord2.x = eyeDepth;
				float3 effectPositionWS = TransformObjectToWorld( ( input.positionOS ).xyz );
				output.effectTexcoord3.xyz = effectPositionWS;

				output.effectTexcoord2.yz = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.w = 0;
				output.effectTexcoord3.w = 0;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				// Jittered. Match the frame.
				output.positionCS = vertexInput.positionCS;
				output.positionCSNoJitter = mul( _NonJitteredViewProjMatrix, mul( UNITY_MATRIX_M, input.positionOS ) );

				float4 prevPos = ( unity_MotionVectorsParams.x == 1 ) ? float4( input.positionOld, 1 ) : input.positionOS;

				#if _ADD_PRECOMPUTED_VELOCITY
					prevPos = prevPos - float4(input.alembicMotionVector, 0);
				#endif

				output.previousPositionCSNoJitter = mul( _PrevViewProjMatrix, mul( UNITY_PREV_MATRIX_M, prevPos ) );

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

				float eyeDepth = input.effectTexcoord2.x;
				float cameraDepthFade66 = (( eyeDepth -_ProjectionParams.y - 0.0 ) / _ViewDistance);
				float DistanceFade124 = ( 1.0 - cameraDepthFade66 );
				float2 uv_Normal = input.effectTexcoord2.yz * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack239 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _DistortionPower );
				unpack239.z = lerp( 1, unpack239.z, saturate(_DistortionPower) );
				float3 tex2DNode239 = unpack239;
				float2 appendResult240 = (float2(tex2DNode239.r , tex2DNode239.g));
				float2 appendResult161 = (float2(_DirectionSpeed.z , _DirectionSpeed.w));
				float3 effectPositionWS = input.effectTexcoord3.xyz;
				float2 appendResult4 = (float2(effectPositionWS.x , effectPositionWS.z));
				float2 panner159 = ( _TimeParameters.x * appendResult161 + appendResult4);
				float3 temp_cast_0 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_1 = (SAMPLE_TEXTURE2D(_Noise02, sampler_Noise02, ( appendResult240 + ( panner159 * ( _Tiling02 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma92 = FastLinearToSRGB( temp_cast_1 );
				float2 appendResult160 = (float2(_DirectionSpeed.x , _DirectionSpeed.y));
				float2 panner157 = ( _TimeParameters.x * appendResult160 + appendResult4);
				float3 temp_cast_2 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 temp_cast_3 = (SAMPLE_TEXTURE2D(_Noise01, sampler_Noise01, ( appendResult240 + ( panner157 * ( _Tiling01 / 10000.0 ) ) ) ).r).xxx;
				float3 linearToGamma91 = FastLinearToSRGB( temp_cast_3 );
				float3 blendOpSrc155 = linearToGamma92;
				float3 blendOpDest155 = ( linearToGamma91 * _Noise01Power );
				float3 lerpBlendMode155 = lerp(blendOpDest155,max( blendOpSrc155, blendOpDest155 ),_Noise02Power);
				float3 Noise121 = ( saturate( lerpBlendMode155 ));
				float saferPower34 = abs( saturate( ( abs( ( _cloudsPosition - effectPositionWS.y ) ) / _cloudsHeight ) ) );
				float Coverage211 = _Coverage;
				float CloudHeight130 = ( 1.0 - pow( saferPower34 , ( 1.0 - Coverage211 ) ) );
				float3 temp_cast_4 = (( 1.0 - (0.0 + (Coverage211 - 0.0) * (1.0 - 0.0) / (0.98 - 0.0)) )).xxx;
				float3 temp_cast_5 = (_Softness).xxx;
				float3 CloudCoverage134 = pow( saturate( (float3( 0,0,0 ) + (( Noise121 * CloudHeight130 ) - temp_cast_4) * (float3( 1,0,0 ) - float3( 0,0,0 )) / (float3( 1,0,0 ) - temp_cast_4)) ) , temp_cast_5 );

				float Alpha = saturate( ( DistanceFade124 * CloudCoverage134 ) ).x;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#ifdef LOD_FADE_CROSSFADE
					LODFadeCrossFade( input.positionCS );
				#endif

				return float4( CalcNdcMotionVectorFromCsPositions( input.positionCSNoJitter, input.previousPositionCSNoJitter ), 0, 0 );
			}
			ENDHLSL
		}

	}
	Fallback Off
}
