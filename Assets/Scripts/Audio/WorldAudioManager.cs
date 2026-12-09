using UnityEngine;

/// <summary>Базовое переключение музыки и звукового окружения.</summary>
public class WorldAudioManager : MonoBehaviour
{
    [SerializeField] private AudioSource musicSource;
    [SerializeField] private AudioSource ambienceSource;
    [SerializeField] private AudioSource weatherSource;

    [SerializeField] private AudioClip dayAmbience;
    [SerializeField] private AudioClip nightAmbience;
    [SerializeField] private AudioClip rainSound;
    [SerializeField] private AudioClip cityMusic;

    public void SetNight(bool night)
    {
        if (ambienceSource == null)
            return;

        AudioClip clip = night ? nightAmbience : dayAmbience;
        if (clip == null || ambienceSource.clip == clip)
            return;

        ambienceSource.clip = clip;
        ambienceSource.loop = true;
        ambienceSource.Play();
    }

    public void SetRain(bool raining)
    {
        if (weatherSource == null)
            return;

        if (!raining || rainSound == null)
        {
            weatherSource.Stop();
            return;
        }

        if (weatherSource.clip != rainSound)
            weatherSource.clip = rainSound;

        weatherSource.loop = true;
        if (!weatherSource.isPlaying)
            weatherSource.Play();
    }

    public void PlayMusic()
    {
        if (musicSource == null || cityMusic == null)
            return;

        musicSource.clip = cityMusic;
        musicSource.loop = true;
        musicSource.Play();
    }

    public void StopMusic()
    {
        if (musicSource != null)
            musicSource.Stop();
    }
}
