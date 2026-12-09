using UnityEngine;

/// <summary>Управление панелью игрового телефона и его вкладками.</summary>
public class PlayerPhone : MonoBehaviour
{
    [SerializeField] private GameObject phonePanel;
    [SerializeField] private GameObject mapPanel;
    [SerializeField] private GameObject contactsPanel;
    [SerializeField] private GameObject missionsPanel;
    [SerializeField] private GameObject settingsPanel;

    public bool IsOpen { get; private set; }

    public void TogglePhone()
    {
        if (IsOpen) ClosePhone();
        else OpenPhone();
    }

    public void OpenPhone()
    {
        IsOpen = true;
        if (phonePanel != null) phonePanel.SetActive(true);
        CloseAllApps();
    }

    public void OpenMap() => ShowApp(mapPanel);
    public void OpenContacts() => ShowApp(contactsPanel);
    public void OpenMissions() => ShowApp(missionsPanel);
    public void OpenSettings() => ShowApp(settingsPanel);

    private void ShowApp(GameObject app)
    {
        if (!IsOpen)
            OpenPhone();

        CloseAllApps();
        if (app != null) app.SetActive(true);
    }

    public void CloseAllApps()
    {
        if (mapPanel != null) mapPanel.SetActive(false);
        if (contactsPanel != null) contactsPanel.SetActive(false);
        if (missionsPanel != null) missionsPanel.SetActive(false);
        if (settingsPanel != null) settingsPanel.SetActive(false);
    }

    public void ClosePhone()
    {
        IsOpen = false;
        CloseAllApps();
        if (phonePanel != null) phonePanel.SetActive(false);
    }
}
