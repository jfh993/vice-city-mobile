using UnityEngine;
using UnityEngine.AI;

/// <summary>Простой цикл перемещения NPC по игровому времени.</summary>
[RequireComponent(typeof(NavMeshAgent))]
public class NPCSchedule : MonoBehaviour
{
    [SerializeField] private Transform home;
    [SerializeField] private Transform workplace;
    [SerializeField] private Transform leisureSpot;
    [SerializeField, Min(0.2f)] private float arrivalDistance = 1.5f;

    private NavMeshAgent agent;
    private int currentRoutine = -1;

    private void Awake()
    {
        agent = GetComponent<NavMeshAgent>();
    }

    private void Update()
    {
        if (WorldClock.Instance == null || agent == null || !agent.isOnNavMesh)
            return;

        float hour = WorldClock.Instance.Hour;
        int routine = hour >= 6f && hour < 9f ? 0 :
                      hour >= 9f && hour < 17f ? 1 :
                      hour >= 17f && hour < 21f ? 2 : 3;

        if (routine != currentRoutine)
        {
            currentRoutine = routine;
            SetDestinationForRoutine(routine);
        }

        if (!agent.pathPending && agent.hasPath &&
            agent.remainingDistance <= Mathf.Max(arrivalDistance, agent.stoppingDistance))
        {
            agent.isStopped = true;
        }
    }

    private void SetDestinationForRoutine(int routine)
    {
        Transform target = routine switch
        {
            0 => workplace,
            1 => leisureSpot,
            2 => home,
            _ => home
        };

        if (target == null)
            return;

        agent.isStopped = false;
        agent.SetDestination(target.position);
    }
}
