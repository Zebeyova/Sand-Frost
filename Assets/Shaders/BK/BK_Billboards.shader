// Standalone Universal Render Pipeline shader.
Shader "BK/Billboards"
{
	Properties
	{
		[HideInInspector] _EmissionColor("Emission Color", Color) = (1,1,1,1)
		[HideInInspector] _AlphaCutoff("Alpha Cutoff ", Range(0, 1)) = 0.5
		[Header(Main Maps)][Space(10)]_MainColor("Leaves Color", Color) = (1,1,1,0)
		_TrunkColor("Trunk Color", Color) = (0,0,0,0)
		_DetailColor("Detail Color", Color) = (1,1,1,1)
		_ColorID("Color ID", 2D) = "white" {}
		_Normal("Normal", 2D) = "bump" {}
		_NormalPower("Normal Power", Range( 0 , 1)) = 1
		[Space(10)][Header(Gradient Parameters)][Space(10)]_GradientColor("Gradient Color", Color) = (1,1,1,0)
		_GradientFalloff("Gradient Falloff", Range( 0 , 2)) = 2
		_GradientPosition("Gradient Position", Range( 0 , 1)) = 0.5
		[Toggle(_INVERTGRADIENT_ON)] _InvertGradient("Invert Gradient", Float) = 0
		[Space(10)][Header(Color Variation)][Space(10)]_ColorVariation("Color Variation", Color) = (1,0,0,0)
		_ColorVariationPower("Color Variation Power", Range( 0 , 1)) = 1
		_NoiseScale("Noise Scale", Float) = 0.5
		_ColorVariationNoise("Color Variation Noise", 2D) = "white" {}
		[Space(10)][Header(Wind)][Space(10)]_WindMultiplier("Wind Multiplier", Float) = 0
		[Toggle(_WINDDEBUGVIEW_ON)] _WindDebugView("WindDebugView", Float) = 0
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

		Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" "Queue"="Geometry" "UniversalMaterialType"="Unlit" }

		Cull Back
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

			#pragma multi_compile_local _ALPHATEST_ON
			#pragma shader_feature_local _RECEIVE_SHADOWS_OFF
			#pragma multi_compile_instancing
			#pragma instancing_options renderinglayer
			#pragma multi_compile_fog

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

			#pragma shader_feature _WINDDEBUGVIEW_ON
			#pragma shader_feature_local _INVERTGRADIENT_ON
			#pragma multi_compile _ _MAIN_LIGHT_SHADOWS _MAIN_LIGHT_SHADOWS_CASCADE _MAIN_LIGHT_SHADOWS_SCREEN
			#pragma multi_compile_fragment _ _SHADOWS_SOFT _SHADOWS_SOFT_LOW _SHADOWS_SOFT_MEDIUM _SHADOWS_SOFT_HIGH
			#pragma multi_compile _ _ADDITIONAL_LIGHTS_VERTEX _ADDITIONAL_LIGHTS
			#pragma multi_compile_fragment _ _ADDITIONAL_LIGHT_SHADOWS
			#pragma multi_compile _ _CLUSTER_LIGHT_LOOP
			#pragma multi_compile _ _MIXED_LIGHTING_SUBTRACTIVE
			// #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
			// #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
			// #pragma multi_compile _ _SHADOWS_SOFT

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				float4 texcoord1 : TEXCOORD1;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
					float3 positionWS : TEXCOORD1;
				#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
					float4 shadowCoord : TEXCOORD2;
				#endif
					float fogFactor : TEXCOORD3;
				float4 effectTexcoord4 : TEXCOORD4;
				float4 lightmapUVOrVertexSH : TEXCOORD5;
				float4 effectTexcoord6 : TEXCOORD6;
				float4 effectTexcoord7 : TEXCOORD7;
				float4 effectTexcoord8 : TEXCOORD8;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);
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

			float3 effectIndirectDiffuse( float2 uvStaticLightmap, float3 normalWS )
			{
			#ifdef LIGHTMAP_ON
				return SampleLightmap( uvStaticLightmap, normalWS );
			#else
				return SampleSH(normalWS);
			#endif
			}

			PackedVaryings VertexFunction( Attributes input  )
			{
				PackedVaryings output = (PackedVaryings)0;
				UNITY_SETUP_INSTANCE_ID(input);
				UNITY_TRANSFER_INSTANCE_ID(input, output);
				UNITY_INITIALIZE_VERTEX_OUTPUT_STEREO(output);

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				float3 effectWorldNormal = TransformObjectToWorldNormal(input.normalOS);
				OUTPUT_LIGHTMAP_UV( input.texcoord1, unity_LightmapST, output.lightmapUVOrVertexSH.xy );
				#if !defined( OUTPUT_SH4 )
				OUTPUT_SH( effectWorldPos, effectWorldNormal, GetWorldSpaceNormalizeViewDir( effectWorldPos ), output.lightmapUVOrVertexSH.xyz );
				#elif UNITY_VERSION > 60000009
				OUTPUT_SH4( effectWorldPos, effectWorldNormal, GetWorldSpaceNormalizeViewDir( effectWorldPos ), output.lightmapUVOrVertexSH.xyz, output.probeOcclusion );
				#else
				OUTPUT_SH4( effectWorldPos, effectWorldNormal, GetWorldSpaceNormalizeViewDir( effectWorldPos ), output.lightmapUVOrVertexSH.xyz );
				#endif
				float3 effectWorldTangent = TransformObjectToWorldDir(input.effectTangent.xyz);
				output.effectTexcoord6.xyz = effectWorldTangent;
				output.effectTexcoord7.xyz = effectWorldNormal;
				float effectVertexTangentSign = input.effectTangent.w * ( unity_WorldTransformParams.w >= 0.0 ? 1.0 : -1.0 );
				float3 effectWorldBitangent = cross( effectWorldNormal, effectWorldTangent ) * effectVertexTangentSign;
				output.effectTexcoord8.xyz = effectWorldBitangent;

				output.effectTexcoord4.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord4.zw = 0;
				output.effectTexcoord6.w = 0;
				output.effectTexcoord7.w = 0;
				output.effectTexcoord8.w = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

					output.positionWS = vertexInput.positionWS;

					output.fogFactor = ComputeFogFactor( vertexInput.positionCS.z );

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
				UNITY_SETUP_INSTANCE_ID( input );
				UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX( input );

					float3 WorldPosition = input.positionWS;

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

					#if defined(REQUIRES_VERTEX_SHADOW_COORD_INTERPOLATOR)
						ShadowCoords = input.shadowCoord;
					#elif defined(MAIN_LIGHT_CALCULATE_SHADOWS)
						ShadowCoords = TransformWorldToShadowCoord( WorldPosition );
					#endif

				float2 uv_ColorID = input.effectTexcoord4.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );
				float2 texCoord36 = input.effectTexcoord4.xy * float2( 1,1 ) + float2( 0,0 );
				#ifdef _INVERTGRADIENT_ON
				float staticSwitch165 = texCoord36.y;
				#else
				float staticSwitch165 = ( 1.0 - texCoord36.y );
				#endif
				float clampResult25 = clamp( ( ( staticSwitch165 + (-2.0 + (_GradientPosition - 0.0) * (1.0 - -2.0) / (1.0 - 0.0)) ) / _GradientFalloff ) , 0.0 , 1.0 );
				float4 lerpResult28 = lerp( _MainColor , _GradientColor , clampResult25);
				float4 blendOpSrc32 = lerpResult28;
				float4 blendOpDest32 = _ColorVariation;
				float4 lerpBlendMode32 = lerp(blendOpDest32,( blendOpDest32/ max( 1.0 - blendOpSrc32, 0.00001 ) ),_ColorVariationPower);
				float2 appendResult22 = (float2(WorldPosition.x , WorldPosition.z));
				float4 lerpResult34 = lerp( lerpResult28 , ( saturate( lerpBlendMode32 )) , ( _ColorVariationPower * pow( SAMPLE_TEXTURE2D(_ColorVariationNoise, sampler_ColorVariationNoise, ( appendResult22 * ( _NoiseScale / 100.0 ) ) ).r , 3.0 ) ));
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float2 appendResult75 = (float2(WorldPosition.x , WorldPosition.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord4.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;
				#ifdef _WINDDEBUGVIEW_ON
				float4 staticSwitch103 = float4( BaseWind99 , 0.0 );
				#else
				float4 staticSwitch103 = ( ( _DetailColor * (ColorID146).b ) + ( ( lerpResult34 * (ColorID146).g ) + ( _TrunkColor * (ColorID146).r ) ) );
				#endif
				float4 Diffuse145 = staticSwitch103;
				float effectLightIntensity = max( max( _MainLightColor.r, _MainLightColor.g ), _MainLightColor.b );
				float4 effectLightColor = float4( _MainLightColor.rgb / effectLightIntensity, effectLightIntensity );
				float effectLightAtten = 0;
				Light effectMainLight = GetMainLight( ShadowCoords );
				effectLightAtten = effectMainLight.distanceAttenuation * effectMainLight.shadowAttenuation;
				float2 uv_Normal = input.effectTexcoord4.xy * _Normal_ST.xy + _Normal_ST.zw;
				float3 unpack6 = UnpackNormalScale( SAMPLE_TEXTURE2D(_Normal, sampler_Normal, uv_Normal ), _NormalPower );
				unpack6.z = lerp( 1, unpack6.z, saturate(_NormalPower) );
				float3 tex2DNode6 = unpack6;
				float3 worldToViewDir52 = mul( UNITY_MATRIX_V, float4( _MainLightPosition.xyz, 0 ) ).xyz;
				float dotResult46 = dot( tex2DNode6 , worldToViewDir52 );
				float4 appendResult48 = (float4(dotResult46 , dotResult46 , dotResult46 , 1.0));
				float4 VertexNormals134 = saturate( appendResult48 );
				float4 clampResult178 = clamp( ( ( effectLightAtten * VertexNormals134 ) + 0.25 ) , float4( 0,0,0,0 ) , float4( 1,1,1,0 ) );
				float3 Normals170 = tex2DNode6;
				float3 effectWorldTangent = input.effectTexcoord6.xyz;
				float3 effectWorldNormal = input.effectTexcoord7.xyz;
				float3 effectWorldBitangent = input.effectTexcoord8.xyz;
				float3 tanToWorld0 = float3( effectWorldTangent.x, effectWorldBitangent.x, effectWorldNormal.x );
				float3 tanToWorld1 = float3( effectWorldTangent.y, effectWorldBitangent.y, effectWorldNormal.y );
				float3 tanToWorld2 = float3( effectWorldTangent.z, effectWorldBitangent.z, effectWorldNormal.z );
				float3 tanNormal55 = Normals170;
				float3 bakedGI55 = effectIndirectDiffuse( input.lightmapUVOrVertexSH.xy, float3(dot(tanToWorld0,tanNormal55), dot(tanToWorld1,tanNormal55), dot(tanToWorld2,tanNormal55)));
				MixRealtimeAndBakedGI(effectMainLight, float3(dot(tanToWorld0,tanNormal55), dot(tanToWorld1,tanNormal55), dot(tanToWorld2,tanNormal55)), bakedGI55, half4(0,0,0,0));
				float4 CustomLighting144 = ( ( effectLightColor * clampResult178 ) + float4( bakedGI55 , 0.0 ) );

				float3 BakedAlbedo = 0;
				float3 BakedEmission = 0;
				float3 Color = ( Diffuse145 * CustomLighting144 ).rgb;
				float Alpha = (ColorID146).a;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;

				#ifdef _ALPHATEST_ON
					clip( Alpha - AlphaClipThreshold );
				#endif

				#if defined(_DBUFFER)
					ApplyDecalToBaseColor(input.positionCS, Color);
				#endif

				#ifdef LOD_FADE_CROSSFADE
					LODFadeCrossFade( input.positionCS );
				#endif

					Color = MixFog( Color, input.fogFactor );

				#ifdef _WRITE_RENDERING_LAYERS
					outRenderingLayers = EncodeMeshRenderingLayer();
				#endif

				return half4( Color, Alpha );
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

			#pragma multi_compile_local _ALPHATEST_ON
			#pragma multi_compile_instancing

			#pragma multi_compile_vertex _ _CASTING_PUNCTUAL_LIGHT_SHADOW

			#pragma vertex vert
			#pragma fragment frag

			#define SHADERPASS SHADERPASS_SHADOWCASTER

			#include_with_pragmas "Packages/com.unity.render-pipelines.universal/ShaderLibrary/DOTS.hlsl"
			#include "Packages/com.unity.render-pipelines.core/ShaderLibrary/Color.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
			#include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/ShaderGraphFunctions.hlsl"

			#if defined(LOD_FADE_CROSSFADE)
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/LODCrossFade.hlsl"
            #endif

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord2 : TEXCOORD2;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord2.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

					input.positionOS.xyz += vertexValue;

				float3 positionWS = TransformObjectToWorld( input.positionOS.xyz );

				float3 normalWS = TransformObjectToWorldDir( input.normalOS );

				#if _CASTING_PUNCTUAL_LIGHT_SHADOW
					float3 lightDirectionWS = normalize(_LightPosition - positionWS);
				#else
					float3 lightDirectionWS = _LightDirection;
				#endif

				float4 positionCS = TransformWorldToHClip(ApplyShadowBias(positionWS, normalWS, lightDirectionWS));

				//code for UNITY_REVERSED_Z is moved into Shadows.hlsl from 6000.0.22 and or higher
				positionCS = ApplyShadowClamping(positionCS);

				output.positionCS = positionCS;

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

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float2 uv_ColorID = input.effectTexcoord2.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				float Alpha = (ColorID146).a;
				float AlphaClipThreshold = 0.5;
				float AlphaClipThresholdShadow = 0.5;

				#ifdef _ALPHATEST_ON
					#ifdef _ALPHATEST_SHADOW_ON
						clip(Alpha - AlphaClipThresholdShadow);
					#else
						clip(Alpha - AlphaClipThreshold);
					#endif
				#endif

				#ifdef LOD_FADE_CROSSFADE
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

			#pragma multi_compile_local _ALPHATEST_ON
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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float4 effectTexcoord3 : TEXCOORD3;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord3.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord3.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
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

				float4 ShadowCoords = float4( 0, 0, 0, 0 );

				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_ColorID = input.effectTexcoord3.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				float Alpha = (ColorID146).a;
				float AlphaClipThreshold = 0.5;

				#ifdef _ALPHATEST_ON
					clip(Alpha - AlphaClipThreshold);
				#endif

				#ifdef LOD_FADE_CROSSFADE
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

			#pragma multi_compile_local _ALPHATEST_ON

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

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

				float2 uv_ColorID = input.effectTexcoord.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				surfaceDescription.Alpha = (ColorID146).a;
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

			#pragma multi_compile_local _ALPHATEST_ON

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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 effectTexcoord : TEXCOORD0;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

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

				float2 uv_ColorID = input.effectTexcoord.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				surfaceDescription.Alpha = (ColorID146).a;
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

        	#pragma multi_compile_local _ALPHATEST_ON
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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 normalOS : NORMAL;
				float4 effectTexcoord : TEXCOORD0;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 clipPosV : TEXCOORD0;
				float3 normalWS : TEXCOORD1;
				float4 effectTexcoord2 : TEXCOORD2;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
			CBUFFER_END

			float WindSpeed;
			float WindPower;
			float WindBurstsSpeed;
			float WindBurstsScale;
			float WindBurstsPower;
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.normalOS = normalize( mul( float4( input.normalOS , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord2.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

					input.positionOS.xyz += vertexValue;

				VertexPositionInputs vertexInput = GetVertexPositionInputs( input.positionOS.xyz );

				output.positionCS = vertexInput.positionCS;
				output.clipPosV = vertexInput.positionCS;
				output.normalWS = TransformObjectToWorldNormal( input.normalOS );
				return output;
			}

			PackedVaryings vert ( Attributes input )
			{
				return VertexFunction( input );
			}

			void frag( PackedVaryings input
				, out half4 outNormalWS : SV_Target0
			#ifdef _WRITE_RENDERING_LAYERS
				, out uint outRenderingLayers : SV_Target1
			#endif
				 )
			{
				float4 ClipPos = input.clipPosV;
				float4 ScreenPos = ComputeScreenPos( input.clipPosV );

				float2 uv_ColorID = input.effectTexcoord2.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				float Alpha = (ColorID146).a;
				float AlphaClipThreshold = 0.5;

				#if _ALPHATEST_ON
					clip( Alpha - AlphaClipThreshold );
				#endif

				#ifdef LOD_FADE_CROSSFADE
					LODFadeCrossFade( input.positionCS );
				#endif

				#if defined(_GBUFFER_NORMALS_OCT)
					float3 normalWS = normalize(input.normalWS);
					float2 octNormalWS = PackNormalOctQuadEncode(normalWS);           // values between [-1, +1], must use fp32 on some platforms
					float2 remappedOctNormalWS = saturate(octNormalWS * 0.5 + 0.5);   // values between [ 0,  1]
					half3 packedNormalWS = PackFloat2To888(remappedOctNormalWS);      // values between [ 0,  1]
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

			#pragma multi_compile_local _ALPHATEST_ON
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

			struct Attributes
			{
				float4 positionOS : POSITION;
				float3 positionOld : TEXCOORD4;
				#if _ADD_PRECOMPUTED_VELOCITY
					float3 alembicMotionVector : TEXCOORD5;
				#endif
				float4 effectTexcoord : TEXCOORD0;
				float3 effectNormal : NORMAL;
				float4 effectTangent : TANGENT;
				UNITY_VERTEX_INPUT_INSTANCE_ID
			};

			struct PackedVaryings
			{
				float4 positionCS : SV_POSITION;
				float4 positionCSNoJitter : TEXCOORD0;
				float4 previousPositionCSNoJitter : TEXCOORD1;
				float4 effectTexcoord2 : TEXCOORD2;
				UNITY_VERTEX_INPUT_INSTANCE_ID
				UNITY_VERTEX_OUTPUT_STEREO
			};

			CBUFFER_START(UnityPerMaterial)
			float4 _DetailColor;
			float4 _ColorID_ST;
			float4 _MainColor;
			float4 _GradientColor;
			float4 _ColorVariation;
			float4 _TrunkColor;
			float4 _Normal_ST;
			float _WindMultiplier;
			float _GradientPosition;
			float _GradientFalloff;
			float _ColorVariationPower;
			float _NoiseScale;
			float _NormalPower;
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
			TEXTURE2D(_ColorID); SAMPLER(sampler_ColorID);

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

				//Calculate new billboard vertex position and normal;
				float3 upCamVec = float3( 0, 1, 0 );
				float3 forwardCamVec = -normalize ( UNITY_MATRIX_V._m20_m21_m22 );
				float3 rightCamVec = normalize( UNITY_MATRIX_V._m00_m01_m02 );
				float4x4 rotationCamMatrix = float4x4( rightCamVec, 0, upCamVec, 0, forwardCamVec, 0, 0, 0, 0, 1 );
				input.effectNormal = normalize( mul( float4( input.effectNormal , 0 ), rotationCamMatrix )).xyz;
				input.effectTangent.xyz = normalize( mul( float4( input.effectTangent.xyz , 0 ), rotationCamMatrix )).xyz;
				input.positionOS.x *= length( GetObjectToWorldMatrix()._m00_m10_m20 );
				input.positionOS.y *= length( GetObjectToWorldMatrix()._m01_m11_m21 );
				input.positionOS.z *= length( GetObjectToWorldMatrix()._m02_m12_m22 );
				input.positionOS = mul( input.positionOS, rotationCamMatrix );
				input.positionOS = mul( GetWorldToObjectMatrix(), float4( input.positionOS.xyz, 0 ) );
				float temp_output_85_0 = ( _TimeParameters.x * WindSpeed );
				float2 appendResult76 = (float2(WindBurstsSpeed , WindBurstsSpeed));
				float3 effectWorldPos = TransformObjectToWorld( (input.positionOS).xyz );
				float2 appendResult75 = (float2(effectWorldPos.x , effectWorldPos.z));
				float2 panner77 = ( 1.0 * _Time.y * appendResult76 + appendResult75);
				float simplePerlin2D80 = snoise( panner77*( WindBurstsScale / 100.0 ) );
				simplePerlin2D80 = simplePerlin2D80*0.5 + 0.5;
				float temp_output_86_0 = ( WindPower * ( simplePerlin2D80 * WindBurstsPower ) );
				float2 texCoord101 = input.effectTexcoord.xy * float2( 1,1 ) + float2( 0,0 );
				float3 appendResult98 = (float3(( ( sin( temp_output_85_0 ) * temp_output_86_0 ) * texCoord101.y ) , 0.0 , ( ( cos( temp_output_85_0 ) * ( temp_output_86_0 * 0.5 ) ) * texCoord101.y )));
				float3 BaseWind99 = appendResult98;

				output.effectTexcoord2.xy = input.effectTexcoord.xy;

				//setting value to unused interpolator channels and avoid initialization warnings
				output.effectTexcoord2.zw = 0;

					float3 defaultVertexValue = float3(0, 0, 0);

				float3 vertexValue = ( ( BaseWind99 * _WindMultiplier ) + 0 );

					input.positionOS.xyz += vertexValue;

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

				float2 uv_ColorID = input.effectTexcoord2.xy * _ColorID_ST.xy + _ColorID_ST.zw;
				float4 ColorID146 = SAMPLE_TEXTURE2D(_ColorID, sampler_ColorID, uv_ColorID );

				float Alpha = (ColorID146).a;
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
