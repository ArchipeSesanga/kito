namespace Kito.Domain;

/// <summary>A child arriving or leaving at one moment.</summary>
public record Movement(DateTimeOffset At, bool Arrived);

/// <summary>Works out where a child is from the day's arrivals and departures.</summary>
public static class ChildDay
{
    // Only the newest movement counts, so a child who was collected and then checked in again is In
    public static (TodayStatus Status, DateTimeOffset? LastEventAt) Summarise(IEnumerable<Movement> movements)
    {
        var last = movements.OrderBy(m => m.At).LastOrDefault();
        if (last is null) return (TodayStatus.NotHere, null);
        return (last.Arrived ? TodayStatus.In : TodayStatus.GoneHome, last.At);
    }

    // A child who comes back has not left yet, so an earlier departure no longer counts
    public static (DateTimeOffset? In, DateTimeOffset? Out) Times(IEnumerable<Movement> movements)
    {
        var all = movements.ToList();
        var arrived = all.Where(m => m.Arrived).Max(m => (DateTimeOffset?)m.At);
        var left = all.Where(m => !m.Arrived && (arrived is null || m.At >= arrived)).Max(m => (DateTimeOffset?)m.At);
        return (arrived, left);
    }
}
