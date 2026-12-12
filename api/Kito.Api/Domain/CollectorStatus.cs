namespace Kito.Api.Domain;

/// <summary>Where a collector request stands. Codes can only be made for Accepted or EmailOnly.</summary>
public enum CollectorStatus { Pending, Accepted, Declined, EmailOnly }