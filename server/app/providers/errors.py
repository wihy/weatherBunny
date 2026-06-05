class ProviderError(Exception):
    pass


class CityNotFound(ProviderError):
    pass


class ProviderUnavailable(ProviderError):
    pass


class AuthError(ProviderError):
    pass
