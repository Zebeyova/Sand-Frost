using UnityEngine;

public static class SnowSurfaceController
{
    private const string TargetShaderName = "Shader Graphs/SnowSurface";

    private static bool IsTargetMaterial(Material material)
    {
        return material != null && material.shader != null && material.shader.name == TargetShaderName;
    }

    private static readonly int PropertyId__BaseMap_0 = Shader.PropertyToID("_BaseMap");
    public static void SetBaseMap(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__BaseMap_0, value);
    }

    private static readonly int PropertyId__TexSize_1 = Shader.PropertyToID("_TexSize");
    public static void SetTexSize(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__TexSize_1, value);
    }

    private static readonly int PropertyId__SnowColor_2 = Shader.PropertyToID("_SnowColor");
    public static void SetSnowColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__SnowColor_2, value);
    }

    private static readonly int PropertyId__HeightMap_3 = Shader.PropertyToID("_HeightMap");
    public static void SetHeightMap(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__HeightMap_3, value);
    }

    private static readonly int PropertyId__SnowlHeight_4 = Shader.PropertyToID("_SnowlHeight");
    public static void SetSnowlHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__SnowlHeight_4, value);
    }

    private static readonly int PropertyId__SnowThickness_5 = Shader.PropertyToID("_SnowThickness");
    public static void SetSnowThickness(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__SnowThickness_5, value);
    }

    private static readonly int PropertyId__SnowAmplitude_6 = Shader.PropertyToID("_SnowAmplitude");
    public static void SetSnowAmplitude(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__SnowAmplitude_6, value);
    }

    private static readonly int PropertyId__NormalMap_7 = Shader.PropertyToID("_NormalMap");
    public static void SetNormalMap(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__NormalMap_7, value);
    }

    private static readonly int PropertyId__NormalStrength_8 = Shader.PropertyToID("_NormalStrength");
    public static void SetNormalStrength(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__NormalStrength_8, value);
    }

    private static readonly int PropertyId__NoiseScale_9 = Shader.PropertyToID("_NoiseScale");
    public static void SetNoiseScale(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__NoiseScale_9, value);
    }

    private static readonly int PropertyId__TrackRT_10 = Shader.PropertyToID("_TrackRT");
    public static void SetTrackRT(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__TrackRT_10, value);
    }

    private static readonly int PropertyId__TrackDepth_11 = Shader.PropertyToID("_TrackDepth");
    public static void SetTrackDepth(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__TrackDepth_11, value);
    }

    private static readonly int PropertyId__RidgeHeight_12 = Shader.PropertyToID("_RidgeHeight");
    public static void SetRidgeHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__RidgeHeight_12, value);
    }

    private static readonly int PropertyId__QueueOffset_13 = Shader.PropertyToID("_QueueOffset");
    public static void Set_QueueOffset(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueOffset_13, value);
    }

    private static readonly int PropertyId__QueueControl_14 = Shader.PropertyToID("_QueueControl");
    public static void Set_QueueControl(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueControl_14, value);
    }

    private static readonly int PropertyId_unity_Lightmaps_15 = Shader.PropertyToID("unity_Lightmaps");
    public static void Setunity_Lightmaps(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_Lightmaps_15, value);
    }

    private static readonly int PropertyId_unity_LightmapsInd_16 = Shader.PropertyToID("unity_LightmapsInd");
    public static void Setunity_LightmapsInd(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_LightmapsInd_16, value);
    }

    private static readonly int PropertyId_unity_ShadowMasks_17 = Shader.PropertyToID("unity_ShadowMasks");
    public static void Setunity_ShadowMasks(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_ShadowMasks_17, value);
    }
}
