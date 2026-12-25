using UnityEngine;

public static class SandSurfaceController
{
    private const string TargetShaderName = "Shader Graphs/SandSurface";

    private static bool IsTargetMaterial(Material material)
    {
        return material != null && material.shader != null && material.shader.name == TargetShaderName;
    }

    private static readonly int PropertyId__BaseMap_0 = Shader.PropertyToID("_BaseMap");
    public static void SetBaseMap(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__BaseMap_0, value);
    }

    private static readonly int PropertyId__NormalMap_1 = Shader.PropertyToID("_NormalMap");
    public static void SetNormalMap(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__NormalMap_1, value);
    }

    private static readonly int PropertyId__SandColor_2 = Shader.PropertyToID("_SandColor");
    public static void SetSandColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__SandColor_2, value);
    }

    private static readonly int PropertyId__TrackRT_3 = Shader.PropertyToID("_TrackRT");
    public static void SetTrackRT(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__TrackRT_3, value);
    }

    private static readonly int PropertyId__FootStepColor_4 = Shader.PropertyToID("_FootStepColor");
    public static void SetFootStepColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__FootStepColor_4, value);
    }

    private static readonly int PropertyId__TrackDepth_5 = Shader.PropertyToID("_TrackDepth");
    public static void SetTrackDepth(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__TrackDepth_5, value);
    }

    private static readonly int PropertyId__RidgeHeight_6 = Shader.PropertyToID("_RidgeHeight");
    public static void SetRidgeHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__RidgeHeight_6, value);
    }

    private static readonly int PropertyId__DeBug_7 = Shader.PropertyToID("_DeBug");
    public static void SetDeBug(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__DeBug_7, value);
    }

    private static readonly int PropertyId__NormalStrength_8 = Shader.PropertyToID("_NormalStrength");
    public static void SetNormalStrength(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__NormalStrength_8, value);
    }

    private static readonly int PropertyId__QueueOffset_9 = Shader.PropertyToID("_QueueOffset");
    public static void Set_QueueOffset(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueOffset_9, value);
    }

    private static readonly int PropertyId__QueueControl_10 = Shader.PropertyToID("_QueueControl");
    public static void Set_QueueControl(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueControl_10, value);
    }

    private static readonly int PropertyId_unity_Lightmaps_11 = Shader.PropertyToID("unity_Lightmaps");
    public static void Setunity_Lightmaps(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_Lightmaps_11, value);
    }

    private static readonly int PropertyId_unity_LightmapsInd_12 = Shader.PropertyToID("unity_LightmapsInd");
    public static void Setunity_LightmapsInd(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_LightmapsInd_12, value);
    }

    private static readonly int PropertyId_unity_ShadowMasks_13 = Shader.PropertyToID("unity_ShadowMasks");
    public static void Setunity_ShadowMasks(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_ShadowMasks_13, value);
    }
}
