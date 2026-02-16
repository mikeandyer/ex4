"""DNSPort - DNS 服務介面。"""

from abc import ABC, abstractmethod


class DNSPort(ABC):

    @abstractmethod
    def create_record(self, subdomain: str) -> dict:
        pass

    @abstractmethod
    def record_exists(self, subdomain: str) -> bool:
        pass
