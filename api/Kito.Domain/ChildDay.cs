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
}
