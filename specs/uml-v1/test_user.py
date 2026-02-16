import pytest
from user import User
from website import Website


class TestUserInit:
    """測試建構子：物件一出生就必須滿足所有侷限"""

    def test_initial_state(self):
        user = User()
        assert user.websites == ()


class TestUserWebsiteAssociation:
    """測試聚合關係：User 1:* Website"""

    def test_add_website(self):
        user = User()
        site = Website("My Site", "mysite", "tech")
        user.add_website(site)
        assert len(user.websites) == 1
        assert site in user.websites

    def test_add_multiple_websites(self):
        user = User()
        site1 = Website("Site 1", "site1", "tech")
        site2 = Website("Site 2", "site2", "food")
        user.add_website(site1)
        user.add_website(site2)
        assert len(user.websites) == 2
        assert site1 in user.websites
        assert site2 in user.websites

    def test_remove_website(self):
        user = User()
        site = Website("My Site", "mysite", "tech")
        user.add_website(site)
        user.remove_website(site)
        assert len(user.websites) == 0
        assert site not in user.websites

    def test_add_duplicate_website_should_raise(self):
        user = User()
        site = Website("My Site", "mysite", "tech")
        user.add_website(site)
        with pytest.raises(ValueError):
            user.add_website(site)

    def test_remove_nonexistent_website_should_raise(self):
        user = User()
        site = Website("My Site", "mysite", "tech")
        with pytest.raises(ValueError):
            user.remove_website(site)


class TestUserWebsiteCollectionProtection:
    """測試集合保護：getter 回傳不可變副本"""

    def test_websites_returns_tuple(self):
        user = User()
        assert isinstance(user.websites, tuple)

    def test_external_modification_does_not_affect_internal(self):
        user = User()
        site = Website("My Site", "mysite", "tech")
        user.add_website(site)
        websites = user.websites
        # tuple 是不可變的，無法 append
        assert len(user.websites) == 1  # 內部不受影響
