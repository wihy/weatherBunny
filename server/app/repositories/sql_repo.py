from sqlalchemy import Integer, String, UniqueConstraint
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column

from ..domain.models import DeviceRegistration


class Base(DeclarativeBase):
    pass


class DeviceRow(Base):
    __tablename__ = "devices"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    device_id: Mapped[str] = mapped_column(String(64), unique=True, index=True)
    platform: Mapped[str] = mapped_column(String(16))
    push_token: Mapped[str] = mapped_column(String(256))
    city: Mapped[str] = mapped_column(String(64))
    push_hour_local: Mapped[int] = mapped_column(Integer, default=8)
    tz: Mapped[str] = mapped_column(String(64), default="UTC")


class SubscriptionRow(Base):
    __tablename__ = "subscriptions"
    __table_args__ = (UniqueConstraint("device_id", "city", name="uq_device_city"),)

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    device_id: Mapped[str] = mapped_column(String(64), index=True)
    city: Mapped[str] = mapped_column(String(64))


class SqlDeviceRepository:
    def __init__(self, session: Session):
        self._session = session

    def register(self, reg: DeviceRegistration) -> DeviceRow:
        row = (self._session.query(DeviceRow)
               .filter_by(device_id=reg.device_id).one_or_none())
        if row is None:
            row = DeviceRow(device_id=reg.device_id)
            self._session.add(row)
        row.platform = reg.platform
        row.push_token = reg.push_token
        row.city = reg.city
        row.push_hour_local = reg.push_hour_local
        row.tz = reg.tz
        self._session.commit()
        return row

    def all(self) -> list[DeviceRow]:
        return self._session.query(DeviceRow).all()


class SqlSubscriptionRepository:
    def __init__(self, session: Session):
        self._session = session

    def cities_for(self, device_id: str) -> list[str]:
        rows = (self._session.query(SubscriptionRow)
                .filter_by(device_id=device_id)
                .order_by(SubscriptionRow.city).all())
        return [r.city for r in rows]

    def add(self, device_id: str, city: str) -> None:
        self._session.add(SubscriptionRow(device_id=device_id, city=city))
        try:
            self._session.commit()
        except IntegrityError:
            self._session.rollback()
            raise

    def remove(self, device_id: str, city: str) -> int:
        count = (self._session.query(SubscriptionRow)
                 .filter_by(device_id=device_id, city=city).delete())
        self._session.commit()
        return count
