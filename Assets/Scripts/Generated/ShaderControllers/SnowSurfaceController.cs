using UnityEngine;

public static class SnowSurfaceController
{
    private const string TargetShaderName = "Shader Graphs/SnowSurface";

    private static bool IsTargetMaterial(Material material)
    {
        return material != null && material.shader != null && material.shader.name == TargetShaderName;
    }

    private static readonly int PropertyId__SnowColor_0 = Shader.PropertyToID("_SnowColor");
    public static void SetSnowColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__SnowColor_0, value);
    }

    private static readonly int PropertyId__SnowThickness_1 = Shader.PropertyToID("_SnowThickness");
    public static void SetSnowThickness(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__SnowThickness_1, value);
    }

    private static readonly int PropertyId__NoiseScale_2 = Shader.PropertyToID("_NoiseScale");
    public static void SetNoiseScale(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__NoiseScale_2, value);
    }

    private static readonly int PropertyId__Emmision_3 = Shader.PropertyToID("_Emmision");
    public static void SetEmmision(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__Emmision_3, value);
    }

    private static readonly int PropertyId__TrackRT_4 = Shader.PropertyToID("_TrackRT");
    public static void SetTrackRT(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__TrackRT_4, value);
    }

    private static readonly int PropertyId__TerrainVertexHeight_5 = Shader.PropertyToID("_TerrainVertexHeight");
    public static void SetTerrainVertexHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__TerrainVertexHeight_5, value);
    }

    private static readonly int PropertyId__QueueOffset_6 = Shader.PropertyToID("_QueueOffset");
    public static void Set_QueueOffset(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueOffset_6, value);
    }

    private static readonly int PropertyId__QueueControl_7 = Shader.PropertyToID("_QueueControl");
    public static void Set_QueueControl(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueControl_7, value);
    }

    private static readonly int PropertyId_unity_Lightmaps_8 = Shader.PropertyToID("unity_Lightmaps");
    public static void Setunity_Lightmaps(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_Lightmaps_8, value);
    }

    private static readonly int PropertyId_unity_LightmapsInd_9 = Shader.PropertyToID("unity_LightmapsInd");
    public static void Setunity_LightmapsInd(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_LightmapsInd_9, value);
    }

    private static readonly int PropertyId_unity_ShadowMasks_10 = Shader.PropertyToID("unity_ShadowMasks");
    public static void Setunity_ShadowMasks(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_ShadowMasks_10, value);
    }
}
