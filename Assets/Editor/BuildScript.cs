using System.IO;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;
using UnityEngine.SceneManagement;

public static class BuildScript
{
    public static void BuildAndroid()
    {
        Directory.CreateDirectory("Assets/Scenes");
        var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

        RenderSettings.ambientLight = new Color(0.55f, 0.58f, 0.62f);
        var sun = new GameObject("Sun").AddComponent<Light>();
        sun.type = LightType.Directional;
        sun.intensity = 1.2f;
        sun.transform.rotation = Quaternion.Euler(50f, -30f, 0f);

        CreateCube("Ground", new Vector3(0f, -0.5f, 0f), new Vector3(180f, 1f, 180f), new Color(0.18f, 0.42f, 0.22f));
        for (int i = -4; i <= 4; i++)
        {
            CreateCube("Road_NS_" + i, new Vector3(i * 18f, 0.02f, 0f), new Vector3(7f, 0.08f, 180f), new Color(0.12f, 0.13f, 0.15f));
            CreateCube("Road_EW_" + i, new Vector3(0f, 0.03f, i * 18f), new Vector3(180f, 0.08f, 7f), new Color(0.12f, 0.13f, 0.15f));
        }
        var random = new System.Random(17);
        for (int x = -4; x < 4; x++)
        for (int z = -4; z < 4; z++)
        {
            if (random.NextDouble() < 0.16) continue;
            float h = 5f + (float)random.NextDouble() * 22f;
            float sx = 5f + (float)random.NextDouble() * 5f;
            float sz = 5f + (float)random.NextDouble() * 5f;
            var tint = Color.HSVToRGB((float)random.NextDouble() * 0.12f + 0.52f, 0.35f, 0.75f);
            CreateCube("Block_" + x + "_" + z, new Vector3(x * 18f + 9f, h * 0.5f, z * 18f + 9f), new Vector3(sx, h, sz), tint);
        }

        var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
        player.name = "Player";
        player.transform.position = new Vector3(0f, 1.2f, -5f);
        Object.DestroyImmediate(player.GetComponent<CapsuleCollider>());
        player.AddComponent<CharacterController>();
        player.AddComponent<SimpleThirdPersonController>();

        var cameraObject = new GameObject("Main Camera");
        cameraObject.tag = "MainCamera";
        var camera = cameraObject.AddComponent<Camera>();
        camera.fieldOfView = 65f;
        cameraObject.AddComponent<AudioListener>();
        var follow = cameraObject.AddComponent<SimpleCameraFollow>();
        follow.target = player.transform;
        cameraObject.transform.position = new Vector3(0f, 6f, -12f);
        cameraObject.transform.LookAt(player.transform.position);

        var eventSystem = new GameObject("EventSystem");
        eventSystem.AddComponent<UnityEngine.EventSystems.EventSystem>();
        eventSystem.AddComponent<UnityEngine.EventSystems.StandaloneInputModule>();

        EditorSceneManager.SaveScene(scene, "Assets/Scenes/Main.unity");
        PlayerSettings.companyName = "Jfh993 Studio";
        PlayerSettings.productName = "VICE CITY MOBILE";
        PlayerSettings.SetApplicationIdentifier(BuildTargetGroup.Android, "com.jfh993.vicecitymobile");
        PlayerSettings.bundleVersion = "0.1.0";
        PlayerSettings.Android.bundleVersionCode = 1;
        PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
        PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
        PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
        EditorUserBuildSettings.buildAppBundle = false;

        var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
        {
            scenes = new[] { "Assets/Scenes/Main.unity" },
            locationPathName = "Build/VICE-CITY-MOBILE.apk",
            target = BuildTarget.Android,
            options = BuildOptions.None
        });
        if (report.summary.result != BuildResult.Succeeded)
            throw new System.Exception("Android build failed: " + report.summary.result);
    }

    private static void CreateCube(string name, Vector3 position, Vector3 scale, Color color)
    {
        var cube = GameObject.CreatePrimitive(PrimitiveType.Cube);
        cube.name = name;
        cube.transform.position = position;
        cube.transform.localScale = scale;
        var material = new Material(Shader.Find("Standard"));
        material.color = color;
        cube.GetComponent<Renderer>().sharedMaterial = material;
    }
}
