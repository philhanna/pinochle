# pinochle.web.schemas
from pydantic import BaseModel


class TeamsRequest(BaseModel):
    """The two partnership display names (§5.2)."""

    ns: str
    ew: str


class SeatRequest(BaseModel):
    """One seat's setup: which position, whose name, human or computer."""

    seat: str
    name: str
    type: str
    can_continue: bool = True


class CreateGameRequest(BaseModel):
    """Body of ``POST /api/admin/games`` (§5.2)."""

    teams: TeamsRequest
    seats: list[SeatRequest]


class SeatDefaultResponse(BaseModel):
    """One seat's starting values for the console's setup form."""

    seat: str
    name: str
    type: str


class TableDefaultsResponse(BaseModel):
    """Body of ``GET /api/admin/defaults``.

    What the console fills its setup form with, so that a table configured in
    ``.env`` need not be retyped every game.  Only defaults: the game is made
    from what the operator submits, not from this.
    """

    teams: TeamsRequest
    seats: list[SeatDefaultResponse]


class SeatResponse(BaseModel):
    """One seat's setup result, including its join link if it is human."""

    seat: str
    name: str
    type: str
    player_id: str
    join_url: str | None = None
    can_continue: bool = True


class CreateGameResponse(BaseModel):
    """Response body of ``POST /api/admin/games`` (§5.2)."""

    game_id: str
    seats: list[SeatResponse]


class AbandonRequest(BaseModel):
    """Body of ``POST /api/admin/games/{id}/abandon``."""

    reason: str


class AcknowledgeRequest(BaseModel):
    """Body of ``POST /api/games/{id}/acknowledge``.

    The hold is named rather than left implicit so that a click which
    arrived a moment late releases nothing instead of releasing whatever
    hold came next (RT-13).
    """

    hold_id: int


class DrawRequest(BaseModel):
    """Body of ``POST /api/games/{id}/draw``."""

    position: int


class BidRequest(BaseModel):
    """Body of ``POST /api/games/{id}/bid``; ``amount`` of ``None`` is a pass."""

    amount: int | None = None


class ContractRequest(BaseModel):
    """Body of ``POST /api/games/{id}/contract``."""

    accept: bool


class TrumpRequest(BaseModel):
    """Body of ``POST /api/games/{id}/trump``."""

    suit: str


class PassRequest(BaseModel):
    """Body of ``POST /api/games/{id}/pass``."""

    cards: list[str]


class PlayRequest(BaseModel):
    """Body of ``POST /api/games/{id}/play``."""

    card: str
