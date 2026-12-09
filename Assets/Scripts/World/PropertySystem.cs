using System;
using System.Collections.Generic;
using UnityEngine;

[Serializable]
public class PropertyDefinition
{
    public string id;
    public string displayName;
    [Min(0)] public int price;
    public Transform entrance;
    public Transform interiorSpawn;
    public Transform exitPoint;
}

/// <summary>
/// Прототип покупки и посещения недвижимости.
/// Для перехода между сценами используйте отдельную scene-loading систему.
/// </summary>
public class PropertySystem : MonoBehaviour
{
    [SerializeField] private Transform player;
    [SerializeField] private List<PropertyDefinition> properties = new List<PropertyDefinition>();

    private PropertyDefinition currentProperty;
    private const string MoneyKey = "VCM_Money";
    private const string OwnedPrefix = "VCM_Property_";

    public int Money => PlayerPrefs.GetInt(MoneyKey, 500);

    public bool BuyProperty(string propertyId)
    {
        PropertyDefinition property = FindProperty(propertyId);
        if (property == null || IsOwned(propertyId))
            return false;

        int money = Money;
        if (money < property.price)
            return false;

        PlayerPrefs.SetInt(MoneyKey, money - property.price);
        PlayerPrefs.SetInt(OwnedPrefix + propertyId, 1);
        PlayerPrefs.Save();
        return true;
    }

    public bool IsOwned(string propertyId)
    {
        return !string.IsNullOrWhiteSpace(propertyId) &&
               PlayerPrefs.GetInt(OwnedPrefix + propertyId, 0) == 1;
    }

    public bool EnterProperty(string propertyId)
    {
        PropertyDefinition property = FindProperty(propertyId);
        if (player == null || property == null ||
            !IsOwned(propertyId) || property.interiorSpawn == null)
            return false;

        currentProperty = property;
        MovePlayer(property.interiorSpawn);
        return true;
    }

    public bool ExitProperty()
    {
        if (player == null || currentProperty == null ||
            currentProperty.exitPoint == null)
            return false;

        MovePlayer(currentProperty.exitPoint);
        currentProperty = null;
        return true;
    }

    private PropertyDefinition FindProperty(string id)
    {
        return properties.Find(p => p != null && p.id == id);
    }

    private void MovePlayer(Transform target)
    {
        CharacterController controller = player.GetComponent<CharacterController>();
        if (controller != null)
            controller.enabled = false;

        player.SetPositionAndRotation(target.position, target.rotation);

        if (controller != null)
            controller.enabled = true;
    }
}
