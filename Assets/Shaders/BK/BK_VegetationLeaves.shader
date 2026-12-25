// Standalone Universal Render Pipeline shader.
Shader "BK/VegetationLeaves"
{
	Properties
	{
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		[Toggle(_HIDESIDES_ON)] _HideSides("Hide Sides", Float) = 0
		_HidePower("Hide Power", Float) = 2.5
		[Header(Main Maps)][Space(10)]_MainColor("Main Color", Color) = (1,1,1,0)
		_Diffuse("Diffuse", 2D) = "white" {}
		_Normal("Normal", 2D) = "bump" {}
		_NormalPower("Normal Power", Range( 0 , 1)) = 0.4456522
		_VertexOcclusionPower("Vertex Occlusion Power", Range( 0 , 1)) = 0
		[Space(10)][Header(Gradient Parameters)][Space(10)]_GradientColor("Gradient Color", Color) = (1,1,1,0)
		_GradientFalloff("Gradient Falloff", Range( 0 , 2)) = 2
		_GradientPosition("Gradient Position", Range( 0 , 1)) = 0.5
		[Toggle(_INVERTGRADIENT_ON)] _InvertGradient("Invert Gradient", Float) = 0
		[Space(10)][Header(Color Variation)][Space(10)]_ColorVariation("Color Variation", Color) = (1,0,0,0)
		_ColorVariationPower("Color Variation Power", Range( 0 , 1)) = 1
		_ColorVariationNoise("Color Variation Noise", 2D) = "white" {}
		_NoiseScale("Noise Scale", Float) = 0.5
		[Space(10)][Header(Multipliers)][Space(10)]_WindMultiplier("BaseWind Multiplier", Float) = 1
		_MicroWindMultiplier("MicroWind Multiplier", Float) = 1
		[Space(10)]_WindTrunkPosition("Wind Trunk Position", Float) = 0
		_WindTrunkContrast("Wind Trunk Contrast", Float) = 10
		[HideInInspector] _texcoord( "", 2D ) = "white" {}

		_TransStrength( "Strength", Range( 0, 50 ) ) = 1
		_TransNormal( "Normal Distortion", Range( 0, 1 ) ) = 0.5
		_TransScattering( "Scattering", Range( 1, 50 ) ) = 2
		_TransDirect( "Direct", Range( 0, 1 ) ) = 0.9
		_TransAmbient( "Ambient", Range( 0, 1 ) ) = 0.1
		_TransShadow( "Shadow", Range( 0, 1 ) ) = 0.5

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
			Tags { "LightMode"="UniversalForwardOnly" }

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_fragment _ _SCREEN_SPACE_OCCLUSION
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile _ LOD_FADE_CROSSFADE
			#pragma multi_compile_fog

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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
			#pragma multi_compile_fragment _ DEBUG_DISPLAY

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

			#pragma shader_feature_local _INVERTGRADIENT_ON
			#pragma shader_feature_local _HIDESIDES_ON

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
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);
			TEXTURE2D(_ColorVariationNoise); SAMPLER(sampler_ColorVariationNoise);
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				output.effectTexcoord9.xy = input.texcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord9.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );
				VertexNormalInputs normalInput = GetVertexNormalInputs( input.normalOS, input.tangentOS );

				output.tSpace0 = float4( normalInput.normalWS, vertexInput.positionWS.x );
				output.tSpace1 = float4( normalInput.tangentWS, vertexInput.positionWS.y );
				output.tSpace2 = float4( normalInput.bitangentWS, vertexInput.positionWS.z );

				#if defined(LIGHTMAP_ON)
					OUTPUT_LIGHTMAP_UV( input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy );
				#endif

				#if defined(DYNAMICLIGHTMAP_ON)
					output.dynamicLightmapUV.xy = input.texcoord2.xy * unity_DynamicLightmapST.xy + unity_DynamicLightmapST.zw;
				#endif

				OUTPUT_SH4( vertexInput.positionWS, normalInput.normalWS.xyz, GetWorldSpaceNormalizeViewDir( vertexInput.positionWS ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );

				#if defined(ENABLE_TERRAIN_PERPIXEL_NORMAL)
					output.lightmapUVOrVertexSH.zw = input.texcoord.xy;
					output.lightmapUVOrVertexSH.xy = input.texcoord.xy * unity_LightmapST.xy + unity_LightmapST.zw;
				#endif

				half3 vertexLight = VertexLighting( vertexInput.positionWS, normalInput.normalWS );

					half fogFactor = ComputeFogFactor( vertexInput.positionCS.z );

				output.fogFactorAndVertexLight = half4(fogFactor, vertexLight);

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
				float3 WorldViewDirection = _WorldSpaceCameraPos.xyz  - WorldPosition;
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

				float2 uv_Diffuse = input.effectTexcoord9.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				#ifdef _INVERTGRADIENT_ON
				float staticSwitch306 = ( 1.0 - WorldNormal.y );
				#else
				float staticSwitch306 = WorldNormal.y;
				#endif
				float clampResult39 = clamp( ( ( staticSwitch306 + (-2.0 + (_GradientPosition - 0.0) * (1.0 - -2.0) / (1.0 - 0.0)) ) / _GradientFalloff ) , 0.0 , 1.0 );
				float4 lerpResult46 = lerp( _MainColor , _GradientColor , clampResult39);
				float4 blendOpSrc53 = lerpResult46;
				float4 blendOpDest53 = _ColorVariation;
				float4 lerpBlendMode53 = lerp(blendOpDest53,( blendOpDest53/ max( 1.0 - blendOpSrc53, 0.00001 ) ),_ColorVariationPower);
				float2 appendResult71 = (float2(WorldPosition.x , WorldPosition.z));
				float4 saferPower161 = abs( SAMPLE_TEXTURE2D(_ColorVariationNoise, sampler_ColorVariationNoise, ( appendResult71 * ( _NoiseScale / 100.0 ) ) ) );
				float4 lerpResult58 = lerp( lerpResult46 , ( saturate( lerpBlendMode53 )) , ( _ColorVariationPower * pow( saferPower161 , 3.0 ) ));
				float MicroWindColor287 = input.effectColor.r;
				float4 lerpResult386 = lerp( tex2DNode56 , ( lerpResult58 * tex2DNode56 ) , ( _MainColor.a * MicroWindColor287 ));
				float4 _Albedo339 = lerpResult386;

				float2 uv_Normal = input.effectTexcoord9.xy * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float3 _Normal342 = unpack65;

				float VertexOcclusion380 = input.effectColor.a;
				float saferPower382 = abs( VertexOcclusion380 );

				float _Opacity231 = tex2DNode56.a;
				float4 effectScreenPosNorm = ScreenPos / ScreenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( WorldViewDirection , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float3 temp_cast_1 = (MicroWindColor287).xxx;

				float3 BaseColor = _Albedo339.rgb;
				float3 Normal = _Normal342;
				float3 Emission = 0;
				float3 Specular = 0.5;
				float Metallic = 0;
				float Smoothness = 0.0;
				float Occlusion = pow( saferPower382 , _VertexOcclusionPower );
				float Alpha = staticSwitch234;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;
				float3 BakedGI = 0;
				float3 RefractionColor = 1;
				float RefractionIndex = 1;
				float3 Transmission = 1;
				float3 Translucency = temp_cast_1;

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

					inputData.fogCoord = input.fogFactorAndVertexLight.x;
					inputData.vertexLighting = input.fogFactorAndVertexLight.yzw;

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

				{
					float shadow = _TransShadow;
					float normal = _TransNormal;
					float scattering = _TransScattering;
					float direct = _TransDirect;
					float ambient = _TransAmbient;
					float strength = _TransStrength;

					#define SUM_LIGHT_TRANSLUCENCY(Light)\
						float3 atten = Light.color * Light.distanceAttenuation;\
						atten = lerp( atten, atten * Light.shadowAttenuation, shadow );\
						half3 lightDir = Light.direction + inputData.normalWS * normal;\
						half VdotL = pow( saturate( dot( inputData.viewDirectionWS, -lightDir ) ), scattering );\
						half3 translucency = atten * ( VdotL * direct + inputData.bakedGI * ambient ) * Translucency;\
						color.rgb += BaseColor * translucency * strength;

					SUM_LIGHT_TRANSLUCENCY( GetMainLight( inputData.shadowCoord ) );

					#if defined(_ADDITIONAL_LIGHTS)
						uint meshRenderingLayers = GetMeshRenderingLayer();
						uint pixelLightCount = GetAdditionalLightsCount();
						#if USE_CLUSTER_LIGHT_LOOP
							[loop] for (uint lightIndex = 0; lightIndex < min(URP_FP_DIRECTIONAL_LIGHTS_COUNT, MAX_VISIBLE_LIGHTS); lightIndex++)
							{
								CLUSTER_LIGHT_LOOP_SUBTRACTIVE_LIGHT_CHECK

								Light light = GetAdditionalLight(lightIndex, inputData.positionWS);
								#ifdef _LIGHT_LAYERS
								if (IsMatchingLightLayer(light.layerMask, meshRenderingLayers))
								#endif
								{
									SUM_LIGHT_TRANSLUCENCY( light );
								}
							}
						#endif
						LIGHT_LOOP_BEGIN( pixelLightCount )
							Light light = GetAdditionalLight(lightIndex, inputData.positionWS);
							#ifdef _LIGHT_LAYERS
							if (IsMatchingLightLayer(light.layerMask, meshRenderingLayers))
							#endif
							{
								SUM_LIGHT_TRANSLUCENCY( light );
							}
						LIGHT_LOOP_END
					#endif
				}

					#ifdef TERRAIN_SPLAT_ADDPASS
						color.rgb = MixFogColor(color.rgb, half3( 0, 0, 0 ), input.fogFactorAndVertexLight.x );
					#else
						color.rgb = MixFog(color.rgb, input.fogFactorAndVertexLight.x);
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

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _HIDESIDES_ON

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
				float4 effectTexcoord3 : TEXCOORD3;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			float3 _LightDirection;
			float3 _LightPosition;

			PackedVaryings VertexFunction( Attributes input )
			{
				PackedVaryings output;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				output.effectTexcoord3.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );
					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

					output.positionWS = positionWS;

				float3 normalWS = TransformObjectToWorldDir(input.normalOS);

				#if _CASTING_PUNCTUAL_LIGHT_SHADOW
					float3 lightDirectionWS = normalize(_LightPosition - positionWS);
				#else
					float3 lightDirectionWS = _LightDirection;
				#endif

				float4 positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, lightDirectionWS));

				#if UNITY_REVERSED_Z
					positionCS.z = min(positionCS.z, positionCS.w * UNITY_NEAR_CLIP_VALUE);
				#else
					positionCS.z = max(positionCS.z, positionCS.w * UNITY_NEAR_CLIP_VALUE);
				#endif

				output.positionCS = positionCS;
				output.clipPosV = positionCS;
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(	PackedVaryings input
						 ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_Diffuse = input.effectTexcoord3.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float _Opacity231 = tex2DNode56.a;
				float4 effectScreenPosNorm = ScreenPos / ScreenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float MicroWindColor287 = input.effectColor.r;
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float Alpha = staticSwitch234;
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

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _HIDESIDES_ON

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
				float4 effectTexcoord3 : TEXCOORD3;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				output.effectTexcoord3.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

					input.positionOS.xyz += vertexValue;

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

			half4 frag(	PackedVaryings input
						 ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

				float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_Diffuse = input.effectTexcoord3.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float _Opacity231 = tex2DNode56.a;
				float4 effectScreenPosNorm = ScreenPos / ScreenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float MicroWindColor287 = input.effectColor.r;
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float Alpha = staticSwitch234;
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
			#define _NORMAL_DROPOFF_TS 1

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _INVERTGRADIENT_ON
			#pragma shader_feature_local _HIDESIDES_ON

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
					float3 positionWS : TEXCOORD0;
				#ifdef EDITOR_VISUALIZATION
					float4 VizUV : TEXCOORD2;
					float4 LightCoord : TEXCOORD3;
				#endif
				float4 effectTexcoord4 : TEXCOORD4;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectColor : COLOR;
				float4 effectTexcoord6 : TEXCOORD6;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);
			TEXTURE2D(_ColorVariationNoise); SAMPLER(sampler_ColorVariationNoise);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				output.effectTexcoord5.xyz = effectWorldNormal;

				float4 effectClipPos = TransformObjectToHClip((input.positionOS).xyz);
				float4 screenPos = ComputeScreenPos(effectClipPos);
				output.effectTexcoord6 = screenPos;

				output.effectTexcoord4.xy = input.texcoord0.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord4.zw = 0;
				output.effectTexcoord5.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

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

			half4 frag(PackedVaryings input  ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float2 uv_Diffuse = input.effectTexcoord4.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float3 effectWorldNormal = input.effectTexcoord5.xyz;
				#ifdef _INVERTGRADIENT_ON
				float staticSwitch306 = ( 1.0 - effectWorldNormal.y );
				#else
				float staticSwitch306 = effectWorldNormal.y;
				#endif
				float clampResult39 = clamp( ( ( staticSwitch306 + (-2.0 + (_GradientPosition - 0.0) * (1.0 - -2.0) / (1.0 - 0.0)) ) / _GradientFalloff ) , 0.0 , 1.0 );
				float4 lerpResult46 = lerp( _MainColor , _GradientColor , clampResult39);
				float4 blendOpSrc53 = lerpResult46;
				float4 blendOpDest53 = _ColorVariation;
				float4 lerpBlendMode53 = lerp(blendOpDest53,( blendOpDest53/ max( 1.0 - blendOpSrc53, 0.00001 ) ),_ColorVariationPower);
				float2 appendResult71 = (float2(WorldPosition.x , WorldPosition.z));
				float4 saferPower161 = abs( SAMPLE_TEXTURE2D(_ColorVariationNoise, sampler_ColorVariationNoise, ( appendResult71 * ( _NoiseScale / 100.0 ) ) ) );
				float4 lerpResult58 = lerp( lerpResult46 , ( saturate( lerpBlendMode53 )) , ( _ColorVariationPower * pow( saferPower161 , 3.0 ) ));
				float MicroWindColor287 = input.effectColor.r;
				float4 lerpResult386 = lerp( tex2DNode56 , ( lerpResult58 * tex2DNode56 ) , ( _MainColor.a * MicroWindColor287 ));
				float4 _Albedo339 = lerpResult386;

				float _Opacity231 = tex2DNode56.a;
				float4 screenPos = input.effectTexcoord6;
				float4 effectScreenPosNorm = screenPos / screenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float3 BaseColor = _Albedo339.rgb;
				float3 Emission = 0;
				float Alpha = staticSwitch234;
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

			Blend One Zero, One Zero
			ZWrite On
			ZTest LEqual
			Offset 0 , 0
			ColorMask RGBA

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _INVERTGRADIENT_ON
			#pragma shader_feature_local _HIDESIDES_ON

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
					float3 positionWS : TEXCOORD0;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectTexcoord3 : TEXCOORD3;
				float4 effectColor : COLOR;
				float4 effectTexcoord4 : TEXCOORD4;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);
			TEXTURE2D(_ColorVariationNoise); SAMPLER(sampler_ColorVariationNoise);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_TRANSFER_INSTANCE_ID( input, output );
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO( output );

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				output.effectTexcoord3.xyz = effectWorldNormal;

				float4 effectClipPos = TransformObjectToHClip((input.positionOS).xyz);
				float4 screenPos = ComputeScreenPos(effectClipPos);
				output.effectTexcoord4 = screenPos;

				output.effectTexcoord2.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;
				output.effectTexcoord3.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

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

			half4 frag(PackedVaryings input  ) : SV_TARGET
			{
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float2 uv_Diffuse = input.effectTexcoord2.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float3 effectWorldNormal = input.effectTexcoord3.xyz;
				#ifdef _INVERTGRADIENT_ON
				float staticSwitch306 = ( 1.0 - effectWorldNormal.y );
				#else
				float staticSwitch306 = effectWorldNormal.y;
				#endif
				float clampResult39 = clamp( ( ( staticSwitch306 + (-2.0 + (_GradientPosition - 0.0) * (1.0 - -2.0) / (1.0 - 0.0)) ) / _GradientFalloff ) , 0.0 , 1.0 );
				float4 lerpResult46 = lerp( _MainColor , _GradientColor , clampResult39);
				float4 blendOpSrc53 = lerpResult46;
				float4 blendOpDest53 = _ColorVariation;
				float4 lerpBlendMode53 = lerp(blendOpDest53,( blendOpDest53/ max( 1.0 - blendOpSrc53, 0.00001 ) ),_ColorVariationPower);
				float2 appendResult71 = (float2(WorldPosition.x , WorldPosition.z));
				float4 saferPower161 = abs( SAMPLE_TEXTURE2D(_ColorVariationNoise, sampler_ColorVariationNoise, ( appendResult71 * ( _NoiseScale / 100.0 ) ) ) );
				float4 lerpResult58 = lerp( lerpResult46 , ( saturate( lerpBlendMode53 )) , ( _ColorVariationPower * pow( saferPower161 , 3.0 ) ));
				float MicroWindColor287 = input.effectColor.r;
				float4 lerpResult386 = lerp( tex2DNode56 , ( lerpResult58 * tex2DNode56 ) , ( _MainColor.a * MicroWindColor287 ));
				float4 _Albedo339 = lerpResult386;

				float _Opacity231 = tex2DNode56.a;
				float4 screenPos = input.effectTexcoord4;
				float4 effectScreenPosNorm = screenPos / screenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float3 BaseColor = _Albedo339.rgb;
				float Alpha = staticSwitch234;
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
			Tags { "LightMode"="DepthNormalsOnly" }

			ZWrite On
			Blend One Zero
			ZTest LEqual
			ZWrite On

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _HIDESIDES_ON

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 tangentOS : TANGENT;
				float4 effectColor : COLOR;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 worldNormal : TEXCOORD1;
				float4 worldTangent : TEXCOORD2;
					float3 positionWS : TEXCOORD3;
				float4 effectTexcoord5 : TEXCOORD5;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Normal); SAMPLER(sampler_Normal);
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				output.effectTexcoord5.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord5.zw = 0;
					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				float3 normalWS = TransformObjectToWorldNormal( input.normalOS );
				float4 tangentWS = float4( TransformObjectToWorldDir( input.tangentOS.xyz ), input.tangentOS.w );

					output.positionWS = vertexInput.positionWS;

				output.worldNormal = normalWS;
				output.worldTangent = tangentWS;

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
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

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );
				float3 WorldNormal = input.worldNormal;
				float4 WorldTangent = input.worldTangent;

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_Normal = input.effectTexcoord5.xy * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack65 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _NormalPower );
				unpack65.z = lerp( 1, unpack65.z, saturate(_NormalPower) );
				float3 _Normal342 = unpack65;

				float2 uv_Diffuse = input.effectTexcoord5.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float _Opacity231 = tex2DNode56.a;
				float4 effectScreenPosNorm = ScreenPos / ScreenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - WorldPosition );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( WorldPosition ) , ddx( WorldPosition ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float MicroWindColor287 = input.effectColor.r;
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				float3 Normal = _Normal342;
				float Alpha = staticSwitch234;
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

			Name "SceneSelectionPass"
			Tags { "LightMode"="SceneSelectionPass" }

			Cull Off
			AlphaToMask Off

			HLSLPROGRAM

			#define _NORMAL_DROPOFF_TS 1

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _HIDESIDES_ON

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
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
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

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				float4 effectClipPos = TransformObjectToHClip((input.positionOS).xyz);
				float4 screenPos = ComputeScreenPos(effectClipPos);
				output.effectTexcoord1 = screenPos;
				output.effectTexcoord2.xyz = effectWorldPos;

				output.effectTexcoord.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;
				output.effectTexcoord2.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_TARGET
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				float2 uv_Diffuse = input.effectTexcoord.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float _Opacity231 = tex2DNode56.a;
				float4 screenPos = input.effectTexcoord1;
				float4 effectScreenPosNorm = screenPos / screenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldPos = input.effectTexcoord2.xyz;
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - effectWorldPos );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( effectWorldPos ) , ddx( effectWorldPos ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float MicroWindColor287 = input.effectColor.r;
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				surfaceDescription.Alpha = staticSwitch234;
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

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

			#pragma shader_feature_local _HIDESIDES_ON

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
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTexcoord1 : TEXCOORD1;
				float4 effectTexcoord2 : TEXCOORD2;
				float4 effectColor : COLOR;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			float MicroFrequency;
			float MicroSpeed;
			float MicroPower;
			TEXTURE2D(_Diffuse); SAMPLER(sampler_Diffuse);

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

			float4 CalculateContrast( float contrastValue, float4 colorTarget )
			{
				float t = 0.5 * ( 1.0 - contrastValue );
				return mul( float4x4( contrastValue,0,0,t, 0,contrastValue,0,t, 0,0,contrastValue,t, 0,0,0,1 ), colorTarget );
			}
			inline float Dither8x8Bayer( int x, int y )
			{
				const float dither[ 64 ] = {
			 1, 49, 13, 61,  4, 52, 16, 64,
			33, 17, 45, 29, 36, 20, 48, 32,
			 9, 57,  5, 53, 12, 60,  8, 56,
			41, 25, 37, 21, 44, 28, 40, 24,
			 3, 51, 15, 63,  2, 50, 14, 62,
			35, 19, 47, 31, 34, 18, 46, 30,
			11, 59,  7, 55, 10, 58,  6, 54,
			43, 27, 39, 23, 42, 26, 38, 22};
				int r = y * 8 + x;
				return dither[r] / 64; // same # of instructions as pre-dividing due to compiler magic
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

				float temp_output_102_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult10_g6 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult11_g6 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner13_g6 = ( 1.0 * _Time.y * appendResult10_g6 + appendResult11_g6);
				float simplePerlin2D17_g6 = snoise( panner13_g6*( WindBurstsScale / 100.0 ) );
				simplePerlin2D17_g6 = simplePerlin2D17_g6*0.5 + 0.5;
				float temp_output_129_0 = ( WindPower * ( simplePerlin2D17_g6 * WindBurstsPower ) );
				float BaseWindColor288 = input.effectColor.g;
				float saferPower297 = abs( ( 1.0 - BaseWindColor288 ) );
				float4 temp_cast_0 = (pow( saferPower297 , _WindTrunkPosition )).xxxx;
				float4 temp_output_299_0 = saturate( CalculateContrast(_WindTrunkContrast,temp_cast_0) );
				float3 appendResult113 = (float3(( ( sin( temp_output_102_0 ) * temp_output_129_0 ) * temp_output_299_0 ).r , 0.0 , ( ( cos( temp_output_102_0 ) * ( temp_output_129_0 * 0.5 ) ) * temp_output_299_0 ).r));
				float3 BaseWind151 = ( appendResult113 * _WindMultiplier );
				float2 temp_cast_3 = (MicroSpeed).xx;
				float3 appendResult49_g6 = (float3(effectWorldPos.x , effectWorldPos.z , effectWorldPos.y));
				float2 panner48_g6 = ( 1.0 * _Time.y * temp_cast_3 + appendResult49_g6.xy);
				float simplePerlin2D47_g6 = snoise( panner48_g6 );
				simplePerlin2D47_g6 = simplePerlin2D47_g6*0.5 + 0.5;
				float3 clampResult42_g6 = clamp( sin( ( MicroFrequency * ( effectWorldPos + simplePerlin2D47_g6 ) ) ) , float3( -1,-1,-1 ) , float3( 1,1,1 ) );
				float MicroWindColor287 = input.effectColor.r;
				float3 MicroWind152 = ( ( ( ( clampResult42_g6 * input.normalOS ) * MicroPower ) * MicroWindColor287 ) * _MicroWindMultiplier );

				float4 effectClipPos = TransformObjectToHClip((input.positionOS).xyz);
				float4 screenPos = ComputeScreenPos(effectClipPos);
				output.effectTexcoord1 = screenPos;
				output.effectTexcoord2.xyz = effectWorldPos;

				output.effectTexcoord.xy = input.effectTexcoord.xy;
				output.effectColor = input.effectColor;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;
				output.effectTexcoord2.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( BaseWind151 + MicroWind152 );

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );
				output.positionCS = TransformWorldToHClip(positionWS);

				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			half4 frag(PackedVaryings input ) : SV_TARGET
			{
				SurfaceDescription surfaceDescription = (SurfaceDescription)0;

				float2 uv_Diffuse = input.effectTexcoord.xy * _Diffuse_ST.xy + _Diffuse_ST.zw;
				float4 tex2DNode56 = SAMPLE_TEXTURE2D(_Diffuse, sampler_Diffuse, uv_Diffuse );
				float _Opacity231 = tex2DNode56.a;
				float4 screenPos = input.effectTexcoord1;
				float4 effectScreenPosNorm = screenPos / screenPos.w;
				effectScreenPosNorm.z = ( UNITY_NEAR_CLIP_VALUE >= 0 ) ? effectScreenPosNorm.z : effectScreenPosNorm.z * 0.5 + 0.5;
				float2 clipScreen217 = abs( effectScreenPosNorm.xy ) * _ScreenParams.xy;
				float dither217 = Dither8x8Bayer( fmod(clipScreen217.x, 8), fmod(clipScreen217.y, 8) );
				float3 effectWorldPos = input.effectTexcoord2.xyz;
				float3 effectWorldViewDir = ( _WorldSpaceCameraPos.xyz - effectWorldPos );
				effectWorldViewDir = normalize(effectWorldViewDir);
				float3 normalizeResult214 = normalize( cross( ddy( effectWorldPos ) , ddx( effectWorldPos ) ) );
				float dotResult200 = dot( effectWorldViewDir , normalizeResult214 );
				float clampResult222 = clamp( ( ( ( 1.0 - ( ( 1.0 - abs( dotResult200 ) ) * 2.0 ) ) * _Opacity231 ) * _HidePower ) , 0.0 , 1.0 );
				float MicroWindColor287 = input.effectColor.r;
				float lerpResult396 = lerp( _Opacity231 , clampResult222 , MicroWindColor287);
				dither217 = step( dither217, lerpResult396 );
				float OpacityDither205 = dither217;
				#ifdef _HIDESIDES_ON
				float staticSwitch234 = OpacityDither205;
				#else
				float staticSwitch234 = _Opacity231;
				#endif

				surfaceDescription.Alpha = staticSwitch234;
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

			#define _NORMAL_DROPOFF_TS 1
			#pragma multi_compile_instancing
			#pragma multi_compile _ LOD_FADE_CROSSFADE

			#define _ALPHATEST_ON 1
			#pragma shader_feature_local _ALPHATEST_ON
			#define _NORMALMAP 1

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

				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 positionCSNoJitter : TEXCOORD0;
				float4 previousPositionCSNoJitter : TEXCOORD1;

				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _Diffuse_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _Normal_ST;
			float _WindTrunkContrast;
			float _WindTrunkPosition;
			float _WindMultiplier;
			float _MicroWindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			float _VertexOcclusionPower;
			float _HidePower;
				float _TransStrength;
				float _TransNormal;
				float _TransScattering;
				float _TransDirect;
				float _TransAmbient;
				float _TransShadow;
			CBUFFER_END

			#ifdef SCENEPICKINGPASS
				float4 _SelectionID;
			#endif

			#ifdef SCENESELECTIONPASS
				int _ObjectId;
				int _PassValue;
			#endif

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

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

				ApplyMotionVectorZBias( output.positionCS );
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

				float Alpha = 1;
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
