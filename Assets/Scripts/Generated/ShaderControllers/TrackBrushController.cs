using UnityEngine;

public static class TrackBrushController
{
    private const string TargetShaderName = "Zebeyova/TrackBrush";

    private static bool IsTargetMaterial(Material material)
    {
        return material != null && material.shader != null && material.shader.name == TargetShaderName;
    }

    private static readonly int PropertyId__MainTex_0 = Shader.PropertyToID("_MainTex");
    public static void SetTrack_History(Material material, Texture value)
    {
        if (IsTargetMaterial(material)) material.SetTexture(PropertyId__MainTex_0, value);
    }

    private static readonly int PropertyId__SegmentEnds_1 = Shader.PropertyToID("_SegmentEnds");
    public static void SetSegment_Ends(Material material, Vector4 value)
    {
        if (IsTargetMaterial(material)) material.SetVector(PropertyId__SegmentEnds_1, value);
    }

    private static readonly int PropertyId__PatchSize_2 = Shader.PropertyToID("_PatchSize");
    public static void SetPatch_Size(Material material, Vector4 value)
    {
        if (IsTargetMaterial(material)) material.SetVector(PropertyId__PatchSize_2, value);
    }

    private static readonly int PropertyId__TrackRadius_3 = Shader.PropertyToID("_TrackRadius");
    public static void SetTrack_Radius(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__TrackRadius_3, value);
    }

    private static readonly int PropertyId__Strength_4 = Shader.PropertyToID("_Strength");
    public static void SetDepression_Strength(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__Strength_4, value);
    }

    private static readonly int PropertyId__RidgeStrength_5 = Shader.PropertyToID("_RidgeStrength");
    public static void SetRidge_Strength(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__RidgeStrength_5, value);
    }

    private static readonly int PropertyId__EdgeSoftness_6 = Shader.PropertyToID("_EdgeSoftness");
    public static void SetEdge_Softness(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId__EdgeSoftness_6, value);
    }

}
