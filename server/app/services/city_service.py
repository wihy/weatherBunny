from ..domain.models import City

CITIES = [
    City("Beijing", "北京", "CN", 39.9042, 116.4074),
    City("Shanghai", "上海", "CN", 31.2304, 121.4737),
    City("Shenzhen", "深圳", "CN", 22.5431, 114.0579),
    City("Guangzhou", "广州", "CN", 23.1291, 113.2644),
    City("Hangzhou", "杭州", "CN", 30.2741, 120.1551),
    City("Chengdu", "成都", "CN", 30.5728, 104.0668),
    City("Harbin", "哈尔滨", "CN", 45.8038, 126.5349),
    City("Tokyo", "东京", "JP", 35.6762, 139.6503),
    City("Singapore", "新加坡", "SG", 1.3521, 103.8198),
    City("London", "伦敦", "GB", 51.5074, -0.1278),
    City("Paris", "巴黎", "FR", 48.8566, 2.3522),
    City("New York", "纽约", "US", 40.7128, -74.0060),
    City("Sydney", "悉尼", "AU", -33.8688, 151.2093),
]


def search_cities(q: str, limit: int = 8) -> list[City]:
    q = q.strip().lower()
    if not q:
        return []
    matches = [c for c in CITIES
               if q in c.name.lower() or q in c.name_zh.lower()]
    return matches[:limit]
