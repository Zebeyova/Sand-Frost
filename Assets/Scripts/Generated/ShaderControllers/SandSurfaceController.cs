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

    private static readonly int PropertyId__TrackRT_2 = Shader.PropertyToID("_TrackRT");
    public static void SetTrackRT(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__TrackRT_2, value);
    }

    private static readonly int PropertyId__FootStepColor_3 = Shader.PropertyToID("_FootStepColor");
    public static void SetFootStepColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__FootStepColor_3, value);
    }

    private static readonly int PropertyId__FootStepDepth_4 = Shader.PropertyToID("_FootStepDepth");
    public static void SetFootStepDepth(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__FootStepDepth_4, value);
    }

    private static readonly int PropertyId__RidgeHeight_5 = Shader.PropertyToID("_RidgeHeight");
    public static void SetRidgeHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__RidgeHeight_5, value);
    }

    private static readonly int PropertyId__SandColor_6 = Shader.PropertyToID("_SandColor");
    public static void SetSandColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId__SandColor_6, value);
    }

    private static readonly int PropertyId__PatchSize_7 = Shader.PropertyToID("_PatchSize");
    public static void SetPatchSize(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__PatchSize_7, value);
    }

    private static readonly int PropertyId__PatchCenter_8 = Shader.PropertyToID("_PatchCenter");
    public static void SetPatchCenter(Material material, Vector4 value)
    {
        if (IsTargetMaterial(material)) material.SetVector(PropertyId__PatchCenter_8, value);
    }

    private static readonly int PropertyId__DeBug_9 = Shader.PropertyToID("_DeBug");
    public static void SetDeBug(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__DeBug_9, value);
    }

    private static readonly int PropertyId__QueueOffset_10 = Shader.PropertyToID("_QueueOffset");
    public static void Set_QueueOffset(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueOffset_10, value);
    }

    private static readonly int PropertyId__QueueControl_11 = Shader.PropertyToID("_QueueControl");
    public static void Set_QueueControl(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__QueueControl_11, value);
    }

    private static readonly int PropertyId_unity_Lightmaps_12 = Shader.PropertyToID("unity_Lightmaps");
    public static void Setunity_Lightmaps(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_Lightmaps_12, value);
    }

    private static readonly int PropertyId_unity_LightmapsInd_13 = Shader.PropertyToID("unity_LightmapsInd");
    public static void Setunity_LightmapsInd(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_LightmapsInd_13, value);
    }

    private static readonly int PropertyId_unity_ShadowMasks_14 = Shader.PropertyToID("unity_ShadowMasks");
    public static void Setunity_ShadowMasks(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId_unity_ShadowMasks_14, value);
    }
}
