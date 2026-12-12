using Kito.Domain;

namespace Kito.Application.Abstractions;

public interface IPickupCodeSigner
{
    /// <summary>The signed text that goes inside the QR code.</summary>
    string Sign(PickupCode code);
}
