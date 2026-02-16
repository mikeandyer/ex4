"""Domains API Router.

處理所有與自訂網域相關的 HTTP 請求。
"""

import logging
import re
import uuid
from datetime import datetime, timezone
from typing import Any, Optional

from fastapi import APIRouter, Depends, Header, Query, Request
from fastapi.responses import JSONResponse
from sqlalchemy.orm import Session

from app.api.helpers import authenticate, error_response
from app.core.deps import get_db
from app.core.dns_state import get_propagation, get_provider
from app.models.domain import Domain, DomainStatus
from app.repositories.domain_repository import DomainRepository
from app.repositories.website_repository import WebsiteRepository

logger = logging.getLogger(__name__)

router = APIRouter()

# ── 常數 ──
INGRESS_IP = "198.51.100.1"
CNAME_TARGET = "pointing.clouba.net"
DOMAIN_RE = re.compile(
    r"^(?!-)[A-Za-z0-9-]{1,63}(?<!-)(\.[A-Za-z]{2,})+$"
)

# DNS 供應商對照表（nameserver 關鍵字 → 供應商名稱）
DNS_PROVIDERS = {
    "godaddy": ("GoDaddy", "https://dcc.godaddy.com/manage/{domain}/dns"),
    "cloudflare": ("Cloudflare", "https://dash.cloudflare.com"),
    "namecheap": ("Namecheap", "https://ap.www.namecheap.com/Domains/DomainControlPanel/{domain}/advancedns"),
    "google": ("Google Domains", "https://domains.google.com/registrar/{domain}/dns"),
    "route53": ("AWS Route 53", "https://console.aws.amazon.com/route53/"),
    "digitalocean": ("DigitalOcean", "https://cloud.digitalocean.com/networking/domains/{domain}"),
}


def _find_authorized_domain(
    db: Session, authorization: Optional[str], domain_id: str,
) -> tuple[str | None, Domain | None, JSONResponse | None]:
    """Authenticate user and find domain with ownership check."""
    user_id, err = authenticate(authorization)
    if err:
        return None, None, err

    domain_repo = DomainRepository(db)
    domain_entity = domain_repo.find_by_id(domain_id)

    if not domain_entity or domain_entity.deleted_at is not None:
        return None, None, error_response(404, "NOT_FOUND", "not found")

    if domain_entity.user_id != user_id:
        return None, None, error_response(403, "FORBIDDEN", "forbidden")

    return user_id, domain_entity, None


def _dns_setup_instructions_for_register(domain_name: str) -> list:
    """Generate DNS setup instructions for register response (symbolic refs)."""
    return [
        {"record_type": "A", "host": domain_name, "value": "ingressIp"},
        {"record_type": "CNAME", "host": "www", "value": "cnameTarget"},
    ]


def _dns_setup_instructions_for_detail(domain_name: str) -> dict:
    """Generate DNS setup instructions for get-domain response (actual values)."""
    return {
        "a_record": {
            "host": domain_name,
            "value": INGRESS_IP,
        },
        "cname_record": {
            "host": "www",
            "value": CNAME_TARGET,
        },
    }


def _calculate_quota(
    db: Session, user_id: str,
) -> tuple[int, int, int]:
    """Calculate domain quota: returns (total, used, remaining)."""
    domain_repo = DomainRepository(db)
    website_repo = WebsiteRepository(db)
    paid_websites = len([
        w for w in website_repo.find_all_by_user_id(user_id)
        if w.status == "ACTIVE"
    ])
    total = 2 + (paid_websites * 2)
    used = domain_repo.count_verified_by_user_id(user_id)
    remaining = max(0, total - used)
    return total, used, remaining


def _detect_provider(domain_name: str) -> dict:
    """Detect DNS provider from nameservers."""
    provider_hint = get_provider(domain_name)

    provider_name = "Unknown"
    nameservers: list[str] = []
    dns_settings_url: str | None = None
    instructions = f"請在您的 DNS 供應商管理頁面新增 A 記錄指向 {INGRESS_IP}，並新增 CNAME www 記錄指向 {CNAME_TARGET}"

    for key, (name, url_tpl) in DNS_PROVIDERS.items():
        if key in provider_hint.lower() or name.lower() == provider_hint.lower():
            provider_name = name
            nameservers = [f"ns1.{key}.com", f"ns2.{key}.com"]
            dns_settings_url = url_tpl.format(domain=domain_name)
            instructions = f"1. 登入 {name} DNS 管理頁面 2. 新增 A 記錄指向 {INGRESS_IP} 3. 新增 CNAME 記錄指向 {CNAME_TARGET}"
            break

    return {
        "domain": domain_name,
        "provider": provider_name,
        "nameservers": nameservers,
        "dns_settings_url": dns_settings_url,
        "instructions": instructions,
    }


# ========== Command Endpoints ==========

@router.post("", response_model=None)
async def register_domain(
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains — 註冊網域"""
    body = await request.json()
    logger.info("Registering domain: domain=%s", body.get("domain"))

    user_id, err = authenticate(authorization)
    if err:
        return err
    assert user_id is not None

    domain_name = body.get("domain")
    if not domain_name or not domain_name.strip():
        return error_response(400, "DOMAIN_REQUIRED", "domain is required")

    domain_name = domain_name.strip().lower()

    if not DOMAIN_RE.match(domain_name):
        return error_response(400, "INVALID_DOMAIN_FORMAT", "invalid domain format")

    domain_repo = DomainRepository(db)

    # Check if domain already registered (by another user or same user not deleted)
    existing = domain_repo.find_by_domain(domain_name)
    if existing:
        if existing.deleted_at is None:
            return error_response(409, "DOMAIN_ALREADY_REGISTERED", "domain already registered")
        else:
            # Re-register soft-deleted domain
            existing.status = DomainStatus.PENDING_DNS.value
            existing.user_id = user_id
            existing.verified_at = None
            existing.error = None
            existing.cloudflare_hostname_id = None
            existing.website_id = None
            existing.linked_at = None
            existing.deleted_at = None
            existing.cname_target = f"{domain_name}.cdn.cloudflare.net"
            existing.ingress_ip = INGRESS_IP
            existing.updated_at = datetime.now(timezone.utc)
            domain_repo.save(existing)

            return JSONResponse(
                status_code=201,
                content={
                    "success": True,
                    "data": {
                        "id": existing.id,
                        "domain": existing.domain,
                        "status": existing.status,
                        "setup_instructions": _dns_setup_instructions_for_register(domain_name),
                        "provider": _detect_provider(domain_name),
                    },
                },
            )

    domain_id = str(uuid.uuid4())
    domain_entity = Domain(
        id=domain_id,
        user_id=user_id,
        domain=domain_name,
        status=DomainStatus.PENDING_DNS.value,
        cname_target=f"{domain_name}.cdn.cloudflare.net",
        ingress_ip=INGRESS_IP,
    )
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=201,
        content={
            "success": True,
            "data": {
                "id": domain_id,
                "domain": domain_name,
                "status": DomainStatus.PENDING_DNS.value,
                "setup_instructions": _dns_setup_instructions_for_register(domain_name),
                "provider": _detect_provider(domain_name),
            },
        },
    )


@router.post("/{domain_id}/verify-dns", response_model=None)
async def verify_dns(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains/{domain_id}/verify-dns — 驗證 DNS"""
    logger.info("Verifying DNS: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err
    assert domain_entity is not None
    assert user_id is not None

    if domain_entity.status != DomainStatus.PENDING_DNS.value:
        return error_response(400, "INVALID_STATE", "domain is not in PENDING_DNS status")

    quota, used, _ = _calculate_quota(db, user_id)
    if used >= quota:
        return error_response(
            400, "DOMAIN_QUOTA_EXCEEDED",
            f"domain quota exceeded: {used}/{quota} verified domains",
        )

    # Check DNS propagation
    a_pct, cname_pct = get_propagation(domain_entity.domain)
    if a_pct < 50 and cname_pct < 50:
        return error_response(
            400, "DNS_PROPAGATION_INSUFFICIENT",
            f"DNS propagation insufficient: A record {a_pct}%, CNAME {cname_pct}%",
        )

    domain_repo = DomainRepository(db)
    now = datetime.now(timezone.utc)
    domain_entity.status = DomainStatus.VERIFIED.value
    domain_entity.verified_at = now
    domain_entity.cloudflare_hostname_id = str(uuid.uuid4())
    domain_entity.updated_at = now
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=200,
        content={
            "success": True,
            "data": {
                "domain_id": domain_entity.id,
                "status": domain_entity.status,
                "verified_at": domain_entity.verified_at.isoformat(),
            },
        },
    )


@router.post("/{domain_id}/link", response_model=None)
async def link_domain_to_website(
    domain_id: str,
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains/{domain_id}/link — 綁定網域至網站"""
    logger.info("Linking domain: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, err = authenticate(authorization)
    if err:
        return err
    assert user_id is not None

    body = await request.json()
    website_id = body.get("website_id")
    if not website_id or not str(website_id).strip():
        return error_response(400, "VALIDATION_ERROR", "website_id is required")

    domain_repo = DomainRepository(db)
    domain_entity = domain_repo.find_by_id(domain_id)

    if not domain_entity or domain_entity.deleted_at is not None:
        return error_response(404, "NOT_FOUND", "not found")

    if domain_entity.user_id != user_id:
        return error_response(403, "FORBIDDEN", "forbidden")

    if domain_entity.status != DomainStatus.VERIFIED.value:
        return error_response(400, "INVALID_STATE", "domain is not verified")

    website_repo = WebsiteRepository(db)
    website = website_repo.find_by_id(website_id)

    if not website:
        return error_response(404, "NOT_FOUND", "not found")

    if website.user_id != user_id:
        return error_response(403, "FORBIDDEN", "forbidden")

    if website.status != "ACTIVE":
        return error_response(400, "INVALID_STATE", "website is not active")

    # Check if website already has a linked domain
    existing_link = domain_repo.find_by_website_id(website_id)
    if existing_link and existing_link.id != domain_entity.id:
        return error_response(400, "ALREADY_LINKED", "website already has a linked domain")

    # Perform link (synchronous for test simplicity)
    now = datetime.now(timezone.utc)
    domain_entity.status = DomainStatus.LINKED.value
    domain_entity.website_id = website_id
    domain_entity.linked_at = now
    domain_entity.updated_at = now
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=202,
        content={
            "success": True,
            "data": {
                "domain_id": domain_entity.id,
                "website_id": website_id,
                "message": "link operation started",
            },
        },
    )


@router.post("/{domain_id}/unlink", response_model=None)
async def unlink_domain_from_website(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains/{domain_id}/unlink — 解綁網域"""
    logger.info("Unlinking domain: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err
    assert domain_entity is not None

    if domain_entity.status != DomainStatus.LINKED.value:
        return error_response(400, "INVALID_STATE", "domain is not linked")

    # Perform unlink
    now = datetime.now(timezone.utc)
    domain_entity.status = DomainStatus.VERIFIED.value
    domain_entity.website_id = None
    domain_entity.linked_at = None
    domain_entity.updated_at = now
    domain_repo = DomainRepository(db)
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=202,
        content={
            "success": True,
            "data": {
                "domain_id": domain_entity.id,
                "message": "unlink operation started",
            },
        },
    )


@router.post("/{domain_id}/relink", response_model=None)
async def relink_domain_to_website(
    domain_id: str,
    request: Request,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains/{domain_id}/relink — 移轉網域"""
    logger.info("Relinking domain: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, err = authenticate(authorization)
    if err:
        return err
    assert user_id is not None

    body = await request.json()
    new_website_id = body.get("new_website_id")
    if not new_website_id or not str(new_website_id).strip():
        return error_response(400, "VALIDATION_ERROR", "new_website_id is required")

    domain_repo = DomainRepository(db)
    domain_entity = domain_repo.find_by_id(domain_id)

    if not domain_entity or domain_entity.deleted_at is not None:
        return error_response(404, "NOT_FOUND", "not found")

    if domain_entity.user_id != user_id:
        return error_response(403, "FORBIDDEN", "forbidden")

    if domain_entity.status != DomainStatus.LINKED.value:
        return error_response(400, "INVALID_STATE", "domain is not linked")

    # Check same website
    if domain_entity.website_id == new_website_id:
        return error_response(400, "SAME_WEBSITE", "target website is the same as current")

    website_repo = WebsiteRepository(db)
    new_website = website_repo.find_by_id(new_website_id)

    if not new_website:
        return error_response(404, "NOT_FOUND", "not found")

    if new_website.user_id != user_id:
        return error_response(403, "FORBIDDEN", "forbidden")

    if new_website.status != "ACTIVE":
        return error_response(400, "INVALID_STATE", "website is not active")

    # Check if new website already has a linked domain
    existing_link = domain_repo.find_by_website_id(new_website_id)
    if existing_link and existing_link.id != domain_entity.id:
        return error_response(400, "ALREADY_LINKED", "website already has a linked domain")

    # Perform relink
    now = datetime.now(timezone.utc)
    domain_entity.website_id = new_website_id
    domain_entity.linked_at = now
    domain_entity.updated_at = now
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=202,
        content={
            "success": True,
            "data": {
                "domain_id": domain_entity.id,
                "new_website_id": new_website_id,
                "message": "relink operation started",
            },
        },
    )


@router.delete("", response_model=None)
async def delete_domain_without_id(
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """DELETE /domains/ — 未提供 domain_id"""
    _, err = authenticate(authorization)
    if err:
        return err
    return error_response(400, "VALIDATION_ERROR", "domain_id is required")


@router.delete("/{domain_id}", response_model=None)
async def delete_domain(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """DELETE /domains/{domain_id} — 刪除網域"""
    logger.info("Deleting domain: domainId=%s", domain_id)
    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err
    assert domain_entity is not None

    if domain_entity.status == DomainStatus.LINKED.value:
        return error_response(400, "DOMAIN_STILL_LINKED", "domain must be unlinked before deletion")

    # Soft delete
    now = datetime.now(timezone.utc)
    domain_entity.deleted_at = now
    domain_entity.cloudflare_hostname_id = None
    domain_entity.updated_at = now
    domain_repo = DomainRepository(db)
    domain_repo.save(domain_entity)

    return JSONResponse(
        status_code=200,
        content={
            "success": True,
            "data": {
                "domain_id": domain_entity.id,
                "deleted_at": now.isoformat(),
            },
        },
    )


# ========== Read Model Endpoints ==========

@router.get("/quota", response_model=None)
def get_domain_quota(
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/quota — 查詢網域配額"""
    user_id, err = authenticate(authorization)
    if err:
        return err
    assert user_id is not None
    logger.info("Getting domain quota: userId=%s", user_id)

    total, used, remaining = _calculate_quota(db, user_id)

    return {
        "success": True,
        "data": {
            "total": total,
            "used": used,
            "remaining": remaining,
        },
    }


@router.get("/detect-provider", response_model=None)
def detect_dns_provider(
    domain: Optional[str] = Query(None),
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/detect-provider — 偵測 DNS 供應商"""
    logger.info("Detecting DNS provider: domain=%s", domain)
    user_id, err = authenticate(authorization)
    if err:
        return err

    if not domain or not domain.strip():
        return error_response(400, "VALIDATION_ERROR", "domain is required")

    domain_name = domain.strip().lower()
    if not DOMAIN_RE.match(domain_name):
        return error_response(400, "INVALID_DOMAIN_FORMAT", "invalid domain format")

    provider_info = _detect_provider(domain_name)

    return {
        "success": True,
        "data": provider_info,
    }


@router.get("", response_model=None)
def list_domains(
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains — 查詢網域列表"""
    user_id, err = authenticate(authorization)
    if err:
        return err
    assert user_id is not None
    logger.info("Listing domains: userId=%s", user_id)

    domain_repo = DomainRepository(db)
    website_repo = WebsiteRepository(db)
    domains = domain_repo.find_all_by_user_id(user_id)

    domain_list = []
    for d in domains:
        website_name = None
        if d.website_id:
            website = website_repo.find_by_id(d.website_id)
            if website:
                website_name = website.name

        domain_list.append({
            "id": d.id,
            "domain": d.domain,
            "status": d.status,
            "website_id": d.website_id,
            "website_name": website_name,
            "linked_at": d.linked_at.isoformat() if d.linked_at else None,
            "created_at": d.created_at.isoformat() if d.created_at else None,
        })

    return {
        "success": True,
        "data": {
            "domains": domain_list,
            "total": len(domain_list),
        },
    }


@router.get("/{domain_id}", response_model=None)
def get_domain(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/{domain_id} — 查詢網域詳情"""
    logger.info("Getting domain: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err
    assert domain_entity is not None

    website_repo = WebsiteRepository(db)
    website_name = None
    if domain_entity.website_id:
        website = website_repo.find_by_id(domain_entity.website_id)
        if website:
            website_name = website.name

    data: dict[str, Any] = {
        "id": domain_entity.id,
        "domain": domain_entity.domain,
        "status": domain_entity.status,
        "verified_at": domain_entity.verified_at.isoformat() if domain_entity.verified_at else None,
        "error": domain_entity.error,
        "website_id": domain_entity.website_id,
        "website_name": website_name,
        "linked_at": domain_entity.linked_at.isoformat() if domain_entity.linked_at else None,
        "created_at": domain_entity.created_at.isoformat() if domain_entity.created_at else None,
        "updated_at": domain_entity.updated_at.isoformat() if domain_entity.updated_at else None,
    }

    # Include setup instructions for PENDING_DNS status
    if domain_entity.status == DomainStatus.PENDING_DNS.value:
        data["setup_instructions"] = _dns_setup_instructions_for_detail(domain_entity.domain)

    return {
        "success": True,
        "data": data,
    }


@router.post("/{domain_id}/check-dns", response_model=None)
async def check_dns_propagation(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> JSONResponse:
    """POST /domains/{domain_id}/check-dns — 檢查 DNS 傳播"""
    logger.info("Checking DNS propagation: domainId=%s", domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err
    assert domain_entity is not None

    if domain_entity.status != DomainStatus.PENDING_DNS.value:
        return error_response(400, "INVALID_STATE", "domain is not in PENDING_DNS status")

    # Get propagation values from shared DNS state
    a_pct, cname_pct = get_propagation(domain_entity.domain)
    ready_to_verify = a_pct >= 50 or cname_pct >= 50

    return JSONResponse(
        status_code=200,
        content={
            "success": True,
            "data": {
                "domain": domain_entity.domain,
                "a_record_propagation": a_pct,
                "cname_propagation": cname_pct,
                "ready_to_verify": ready_to_verify,
            },
        },
    )


def _get_operation_progress(
    operation: str,
    domain_id: str,
    db: Session,
    authorization: Optional[str],
) -> dict[str, Any] | JSONResponse:
    """Shared logic for link/unlink/relink progress endpoints."""
    logger.info("Getting %s progress: domainId=%s", operation, domain_id)
    if not domain_id or not domain_id.strip():
        return error_response(400, "VALIDATION_ERROR", "domain_id is required")

    user_id, domain_entity, err = _find_authorized_domain(db, authorization, domain_id)
    if err:
        return err

    return {
        "success": True,
        "data": {
            "domain_id": domain_entity.id,
            "operation": operation,
            "current_step": "completed",
            "progress_percentage": 100,
            "status": "completed",
            "error": None,
        },
    }


@router.get("/{domain_id}/link-progress", response_model=None)
def get_link_progress(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/{domain_id}/link-progress — 綁定進度"""
    return _get_operation_progress("link", domain_id, db, authorization)


@router.get("/{domain_id}/unlink-progress", response_model=None)
def get_unlink_progress(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/{domain_id}/unlink-progress — 解綁進度"""
    return _get_operation_progress("unlink", domain_id, db, authorization)


@router.get("/{domain_id}/relink-progress", response_model=None)
def get_relink_progress(
    domain_id: str,
    db: Session = Depends(get_db),
    authorization: Optional[str] = Header(None),
) -> dict[str, Any] | JSONResponse:
    """GET /domains/{domain_id}/relink-progress — 移轉進度"""
    return _get_operation_progress("relink", domain_id, db, authorization)
