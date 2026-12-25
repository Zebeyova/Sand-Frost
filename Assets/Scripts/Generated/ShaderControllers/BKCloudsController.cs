using UnityEngine;

// Generated-style controller for Assets/Shaders/BK/BK_Clouds.shader.
// Keep material property writes in this controller so callers do not duplicate
// shader property names or PropertyToID declarations.
public static class BKCloudsController
{
    private const string TargetShaderName = "BK/Clouds";

    private static bool IsTargetMaterial(Material material)
    {
        return material != null && material.shader != null && material.shader.name == TargetShaderName;
    }

    private static readonly int PropertyId_cloudsPosition = Shader.PropertyToID("_cloudsPosition");
    public static void SetCloudsPosition(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId_cloudsPosition, value);
    }

    private static readonly int PropertyId_cloudsHeight = Shader.PropertyToID("_cloudsHeight");
    public static void SetCloudsHeight(Material material, float value)
    {
        if (IsTargetMaterial(material)) material.SetFloat(PropertyId_cloudsHeight, value);
    }

    private static readonly int PropertyId_ScatteringColor = Shader.PropertyToID("_ScatteringColor");
    public static void SetScatteringColor(Material material, Color value)
    {
        if (IsTargetMaterial(material)) material.SetColor(PropertyId_ScatteringColor, value);
    }
}
