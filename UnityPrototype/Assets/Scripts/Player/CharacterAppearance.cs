using UnityEngine;

/// <summary>Переключает заранее подготовленные варианты одежды персонажа.</summary>
public class CharacterAppearance : MonoBehaviour
{
    [SerializeField] private GameObject[] outfits;
    private const string OutfitKey = "VCM_SelectedOutfit";

    public int CurrentOutfit { get; private set; }

    private void Start()
    {
        ApplyOutfit(PlayerPrefs.GetInt(OutfitKey, 0), false);
    }

    public void ApplyOutfit(int index)
    {
        ApplyOutfit(index, true);
    }

    private void ApplyOutfit(int index, bool save)
    {
        if (outfits == null || outfits.Length == 0)
            return;

        CurrentOutfit = Mathf.Clamp(index, 0, outfits.Length - 1);

        for (int i = 0; i < outfits.Length; i++)
        {
            if (outfits[i] != null)
                outfits[i].SetActive(i == CurrentOutfit);
        }

        if (save)
        {
            PlayerPrefs.SetInt(OutfitKey, CurrentOutfit);
            PlayerPrefs.Save();
        }
    }

    public void NextOutfit()
    {
        if (outfits == null || outfits.Length == 0)
            return;

        ApplyOutfit((CurrentOutfit + 1) % outfits.Length);
    }
}
