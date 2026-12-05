using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using UnityEditor;
using UnityEngine;
using UnityEngine.Rendering;

namespace Editor
{
    public sealed class ShaderControllerGenerator : EditorWindow
    {
        private const string OutputFolder = "Assets/Scripts/Generated/ShaderControllers";
        private readonly List<ShaderEntry> entries = new();
        private Vector2 scroll;
        private bool includePackages;

        private sealed class ShaderEntry
        {
            public string path;
            public Shader shader;
            public string className;
            public bool selected;
        }

        [MenuItem("Tools/ZLibTools/Generate Shader Controllers...")]
        private static void OpenWindow()
        {
            var window = GetWindow<ShaderControllerGenerator>(true, "Shader Controllers", true);
            window.minSize = new Vector2(560, 420);
            window.RefreshList();
            window.Show();
        }

        private void OnGUI()
        {
            EditorGUILayout.LabelField("Shader 控制脚本生成器", EditorStyles.boldLabel);
            EditorGUILayout.HelpBox("勾选需要生成的 Shader 或 Shader Graph。会生成静态工具类，可从其他脚本传入 Material 直接调用，无需挂载组件。", MessageType.Info);

            using (new EditorGUILayout.HorizontalScope(EditorStyles.toolbar))
            {
                if (GUILayout.Button("全选", EditorStyles.toolbarButton, GUILayout.Width(55))) SetAll(true);
                if (GUILayout.Button("全不选", EditorStyles.toolbarButton, GUILayout.Width(65))) SetAll(false);
                GUILayout.FlexibleSpace();
                bool nextIncludePackages = GUILayout.Toggle(includePackages, "包含 Packages", EditorStyles.toolbarButton);
                if (nextIncludePackages != includePackages)
                {
                    includePackages = nextIncludePackages;
                    RefreshList();
                }
                if (GUILayout.Button("刷新", EditorStyles.toolbarButton, GUILayout.Width(50))) RefreshList();
            }

            using (var scrollView = new EditorGUILayout.ScrollViewScope(scroll))
            {
                scroll = scrollView.scrollPosition;
                foreach (var entry in entries)
                {
                    using (new EditorGUILayout.HorizontalScope())
                    {
                        entry.selected = EditorGUILayout.Toggle(entry.selected, GUILayout.Width(18));
                        EditorGUILayout.ObjectField(entry.shader, typeof(Shader), false, GUILayout.Width(230));
                        EditorGUILayout.LabelField(entry.path, EditorStyles.miniLabel);
                    }
                }
            }

            int selectedCount = entries.Count(entry => entry.selected);
            using (new EditorGUILayout.HorizontalScope())
            {
                GUILayout.Label($"已选择 {selectedCount} / {entries.Count}");
                GUILayout.FlexibleSpace();
                using (new EditorGUI.DisabledScope(selectedCount == 0))
                {
                    if (GUILayout.Button("生成所选脚本", GUILayout.Width(140), GUILayout.Height(28)))
                        GenerateSelectedEntries();
                }
            }
        }

        private void RefreshList()
        {
            string[] roots = includePackages ? new[] { "Assets", "Packages" } : new[] { "Assets" };
            var assetPaths = new HashSet<string>();
            foreach (string query in new[] { "t:Shader", "t:ShaderGraph" })
            {
                foreach (string guid in AssetDatabase.FindAssets(query, roots))
                    assetPaths.Add(AssetDatabase.GUIDToAssetPath(guid));
            }

            var previous = entries.ToDictionary(entry => entry.path, entry => entry.selected);
            entries.Clear();
            foreach (string path in assetPaths.OrderBy(path => path))
            {
                Shader shader = LoadShaderAtPath(path);
                if (shader == null) continue;
                entries.Add(new ShaderEntry
                {
                    path = path,
                    shader = shader,
                    selected = previous.TryGetValue(path, out bool wasSelected) && wasSelected
                });
            }

            var classNameCounts = entries.GroupBy(entry => ToIdentifier(Path.GetFileNameWithoutExtension(entry.path), "Shader") + "Controller")
                .ToDictionary(group => group.Key, group => group.Count());
            foreach (var entry in entries)
            {
                string baseName = ToIdentifier(Path.GetFileNameWithoutExtension(entry.path), "Shader") + "Controller";
                entry.className = classNameCounts[baseName] == 1
                    ? baseName
                    : baseName + "_" + AssetDatabase.AssetPathToGUID(entry.path).Substring(0, 8);
            }
            Repaint();
        }

        private void SetAll(bool selected)
        {
            foreach (var entry in entries) entry.selected = selected;
        }

        private void GenerateSelectedEntries()
        {
            var selectedEntries = entries.Where(entry => entry.selected).ToList();
            Directory.CreateDirectory(OutputFolder);
            int generated = 0;
            try
            {
                for (int i = 0; i < selectedEntries.Count; i++)
                {
                    var entry = selectedEntries[i];
                    WriteController(entry.shader, entry.className);
                    generated++;
                    EditorUtility.DisplayProgressBar("生成 Shader 控制脚本", entry.shader.name,
                        (float)(i + 1) / selectedEntries.Count);
                }
            }
            finally
            {
                EditorUtility.ClearProgressBar();
            }

            AssetDatabase.Refresh();
            EditorUtility.DisplayDialog("生成完成", $"已生成 {generated} 个脚本。\n目录：{OutputFolder}", "确定");
        }

        private static void WriteController(Shader shader, string className)
        {
            string filePath = $"{OutputFolder}/{className}.cs";
            File.WriteAllText(filePath, BuildSource(shader, className), new UTF8Encoding(false));
        }

        private static string BuildSource(Shader shader, string className)
        {
            var output = new StringBuilder();
            output.AppendLine("using UnityEngine;");
            output.AppendLine();
            output.AppendLine($"public static class {className}");
            output.AppendLine("{");
            output.AppendLine($"    private const string TargetShaderName = \"{Escape(shader.name)}\";");
            output.AppendLine();
            output.AppendLine("    private static bool IsTargetMaterial(Material material)");
            output.AppendLine("    {");
            output.AppendLine("        return material != null && material.shader != null && material.shader.name == TargetShaderName;");
            output.AppendLine("    }");

            var generatedMethods = new HashSet<string>();
            for (int i = 0; i < shader.GetPropertyCount(); i++)
            {
                if (!TryGetSetter(shader.GetPropertyType(i), out string type, out string setter)) continue;
                string propertyName = shader.GetPropertyName(i);
                string baseMethodName = "Set" + ToIdentifier(shader.GetPropertyDescription(i), "Property");
                // Skip duplicate method names so each generated script remains compilable.
                if (!generatedMethods.Add(baseMethodName)) continue;
                string methodName = baseMethodName;
                string idName = "PropertyId_" + ToIdentifier(propertyName, "Property") + "_" + i;

                output.AppendLine();
                output.AppendLine($"    private static readonly int {idName} = Shader.PropertyToID(\"{Escape(propertyName)}\");");
                output.AppendLine($"    public static void {methodName}(Material material, {type} value)");
                output.AppendLine("    {");
                output.AppendLine($"        if (IsTargetMaterial(material)) material.{setter}({idName}, value);");
                output.AppendLine("    }");
            }

            output.AppendLine("}");
            return output.ToString();
        }

        private static Shader LoadShaderAtPath(string path)
        {
            Shader shader = AssetDatabase.LoadAssetAtPath<Shader>(path);
            if (shader != null) return shader;
            foreach (Object asset in AssetDatabase.LoadAllAssetsAtPath(path))
                if (asset is Shader subAssetShader) return subAssetShader;
            return null;
        }

        private static bool TryGetSetter(ShaderPropertyType propertyType, out string type, out string setter)
        {
            switch (propertyType)
            {
                case ShaderPropertyType.Float:
                case ShaderPropertyType.Range: type = "float"; setter = "SetFloat"; return true;
                case ShaderPropertyType.Int: type = "int"; setter = "SetInteger"; return true;
                case ShaderPropertyType.Color: type = "Color"; setter = "SetColor"; return true;
                case ShaderPropertyType.Vector: type = "Vector4"; setter = "SetVector"; return true;
                case ShaderPropertyType.Texture: type = "Texture"; setter = "SetTexture"; return true;
                default: type = null; setter = null; return false;
            }
        }

        private static string ToIdentifier(string value, string fallback)
        {
            string result = Regex.Replace(value ?? string.Empty, "[^A-Za-z0-9_]", "_");
            if (string.IsNullOrWhiteSpace(result)) result = fallback;
            if (char.IsDigit(result[0])) result = "_" + result;
            return result;
        }

        private static string Escape(string value) => value.Replace("\\", "\\\\").Replace("\"", "\\\"");
    }
}
