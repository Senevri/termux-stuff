import os
import logging
from contextlib import asynccontextmanager
import httpx2

from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import StreamingResponse, Response
from starlette.background import BackgroundTask
from starlette.routing import Route

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("httpx2")

DEFAULT_BACKEND = os.getenv("PROXY_URL", "http://192.168.1.156:8000")

HOP_BY_HOP = {
    "host",
    "connection",
    "keep-alive",
    "proxy-authenticate",
    "proxy-authorization",
    "te",
    "trailers",
    "transfer-encoding",
    "upgrade",
    "content-length",
}


class ContentHandler:
    async def get_endpoint(self, request: Request, body: bytes) -> str | None:
        return None


class Proxy:
    def __init__(
        self,
        backend: str = DEFAULT_BACKEND,
        contenthandler: ContentHandler | None = None,
        timeout: float | None = None,
        trust_env: bool = False,
    ):
        self.fallback_backend = backend.rstrip("/")
        self.contenthandler = contenthandler or ContentHandler()
        self.client = httpx2.AsyncClient(timeout=timeout, trust_env=trust_env)
        self.app = Starlette(
            routes=[
                Route(
                    "/{path:path}",
                    self.handle,
                    methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
                ),
            ],
            lifespan=self.lifespan,
        )

    @staticmethod
    def pass_headers(headers) -> dict[str, str]:
        return {k: v for k, v in headers.items() if k.lower() not in HOP_BY_HOP}

    @staticmethod
    def build_url(base_url: str, request: Request) -> str:
        url = f"{base_url.rstrip('/')}{request.url.path}"
        if request.url.query:
            url = f"{url}?{request.url.query}"
        return url

    async def handle(self, request: Request) -> Response:
        body = await request.body()
        endpoint = await self.contenthandler.get_endpoint(request, body)
        base = (endpoint or self.fallback_backend).rstrip("/")
        url = self.build_url(base, request)

        try:
            upstream_request = self.client.build_request(
                request.method,
                url,
                headers=self.pass_headers(request.headers),
                content=body,
            )
            upstream = await self.client.send(upstream_request, stream=True)

            return StreamingResponse(
                upstream.aiter_raw(),
                status_code=upstream.status_code,
                headers=self.pass_headers(upstream.headers),
                media_type=upstream.headers.get("content-type"),
                background=BackgroundTask(upstream.aclose),
            )
        except httpx2.ConnectError:
            logger.exception("Backend connection failed: %s", url)
            return Response("Bad Gateway", status_code=502)

    @asynccontextmanager
    async def lifespan(self, _app: Starlette):
        yield
        await self.client.aclose()


proxy = Proxy(contenthandler=ContentHandler())
app = proxy.app
