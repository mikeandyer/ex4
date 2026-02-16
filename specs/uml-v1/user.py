from website import Website


class User:
    def __init__(self) -> None:
        self._websites: list[Website] = []  # 聚合：1:*（0..* 個 Website）

    # ===== 關聯管理 =====
    def add_website(self, website: 'Website') -> None:
        if website in self._websites:
            raise ValueError("該網站已屬於此使用者")
        self._websites.append(website)

    def remove_website(self, website: 'Website') -> None:
        if website not in self._websites:
            raise ValueError("該網站不屬於此使用者")
        self._websites.remove(website)

    # ===== Getter =====
    @property
    def websites(self) -> tuple['Website', ...]:
        return tuple(self._websites)  # 集合保護：回傳不可變副本
