namespace Kito.Application.Common;

public enum ErrorKind { NotFound, Invalid, Conflict }

/// <summary>Why a use case refused. The API layer decides which HTTP status that is.</summary>
public record Error(ErrorKind Kind, string? Title = null, string? Detail = null)
{
    // "Not yours" and "doesn't exist" look the same on purpose
    public static readonly Error NotFound = new(ErrorKind.NotFound);
    public static Error Invalid(string detail) => new(ErrorKind.Invalid, Detail: detail);
    public static Error Conflict(string title, string detail) => new(ErrorKind.Conflict, title, detail);
}

/// <summary>The outcome of a use case that returns nothing.</summary>
public class Result
{
    public Error? Error { get; }
    protected Result(Error? error) => Error = error;

    public static readonly Result Success = new((Error?)null);
    public static implicit operator Result(Error error) => new(error);
}

/// <summary>The outcome of a use case that returns a value.</summary>
public sealed class Result<T> : Result
{
    public T? Value { get; }
    private Result(T? value, Error? error) : base(error) => Value = value;

    public static implicit operator Result<T>(T value) => new(value, null);
    public static implicit operator Result<T>(Error error) => new(default, error);
}
