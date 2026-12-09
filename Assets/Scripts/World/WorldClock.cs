using UnityEngine;

/// <summary>Единые игровые часы для освещения, NPC и расписаний.</summary>
public sealed class WorldClock : MonoBehaviour
{
    public static WorldClock Instance { get; private set; }

    [Range(0f, 23.99f)] public float startHour = 8f;
    [Min(1f)] public float fullDayLengthMinutes = 20f;
    [SerializeField] private bool pauseClock;

    public float Hour { get; private set; }
    public float NormalizedTime => Hour / 24f;
    public bool IsNight => Hour < 6f || Hour >= 20f;

    private void Awake()
    {
        if (Instance != null && Instance != this)
        {
            Destroy(gameObject);
            return;
        }

        Instance = this;
        Hour = Mathf.Repeat(startHour, 24f);
    }

    private void Update()
    {
        if (pauseClock || fullDayLengthMinutes <= 0f)
            return;

        Hour = Mathf.Repeat(
            Hour + 24f * Time.deltaTime / (fullDayLengthMinutes * 60f),
            24f);
    }

    public void SetHour(float hour)
    {
        Hour = Mathf.Repeat(hour, 24f);
    }

    private void OnDestroy()
    {
        if (Instance == this)
            Instance = null;
    }
}
