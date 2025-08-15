import os
import requests
import typing as t
from datetime import datetime
from sqlmesh.core.config import Config, ModelDefaultsConfig
from sqlmesh.core.notification_target import (
    GenericNotificationTarget,
    NotificationStatus,
)
from sqlmesh.utils.errors import AuditError


class TeamsWebhookNotificationTarget(GenericNotificationTarget):
    """Custom Teams webhook notification target"""

    def __init__(self, url: str, notify_on: t.List[str] = None, **kwargs):
        super().__init__(notify_on=notify_on or [], **kwargs)
        self._teams_url = url

    @property
    def url(self):
        return self._teams_url

    def send(
        self,
        notification_status: NotificationStatus,
        msg: str,
        audit_error: t.Optional[AuditError] = None,
        exc: t.Optional[str] = None,
        **kwargs,
    ) -> None:
        """Send notification to Teams webhook"""

        # Determine color based on status
        color_map = {
            NotificationStatus.SUCCESS: "28a745",  # Green
            NotificationStatus.FAILURE: "dc3545",  # Red
            NotificationStatus.WARNING: "ffc107",  # Yellow
            NotificationStatus.INFO: "007bff",  # Blue
            NotificationStatus.PROGRESS: "6c757d",  # Gray
        }

        # Determine emoji based on status
        emoji_map = {
            NotificationStatus.SUCCESS: "✅",
            NotificationStatus.FAILURE: "❌",
            NotificationStatus.WARNING: "⚠️",
            NotificationStatus.INFO: "🔔",
            NotificationStatus.PROGRESS: "⏳",
        }

        # Build error details if present
        facts = [
            {
                "name": "Status",
                "value": notification_status
                if isinstance(notification_status, str)
                else notification_status.value,
            },
            {"name": "Message", "value": msg},
            {
                "name": "Timestamp",
                "value": datetime.now().strftime("%Y-%m-%d %H:%M:%S UTC"),
            },
        ]

        if audit_error:
            facts.extend(
                [
                    {"name": "Audit", "value": audit_error.audit_name},
                    {"name": "Model", "value": audit_error.model_name},
                    {"name": "Count", "value": str(audit_error.count)},
                ]
            )
        elif exc:
            facts.append(
                {
                    "name": "Error Details",
                    "value": exc[:500] + "..." if len(exc) > 500 else exc,
                }
            )

        # Get status value properly
        status_value = (
            notification_status
            if isinstance(notification_status, str)
            else notification_status.value
        )

        payload = {
            "@type": "MessageCard",
            "@context": "https://schema.org/extensions",
            "summary": f"SQLMesh {status_value}",
            "themeColor": color_map.get(notification_status, "007bff"),
            "title": f"{emoji_map.get(notification_status, '🔔')} SQLMesh {status_value.title()}",
            "text": msg,
            "sections": [{"facts": facts}],
            "potentialAction": [
                {
                    "@type": "OpenUri",
                    "name": "View Logs in Kibana",
                    "targets": [
                        {
                            "os": "default",
                            "uri": "https://data-platform-opensearch-dashboards-prod-oke-thor.k8s.tryg.net/app/data-explorer/discover#?_a=(discover:(columns:!(message),isDirty:!f,sort:!()),metadata:(indexPattern:b5ad2fd0-71da-11ef-9fe7-6784140e9cef,view:discover))&_g=(filters:!(),refreshInterval:(pause:!t,value:0),time:(from:now-1d,to:now))&_q=(filters:!(('$state':(store:appState),meta:(alias:!n,disabled:!f,index:b5ad2fd0-71da-11ef-9fe7-6784140e9cef,key:kubernetes.namespace_name,negate:!f,params:(query:ws-sdp-nordic-group),type:phrase),query:(match_phrase:(kubernetes.namespace_name:ws-sdp-nordic-group))),('$state':(store:appState),meta:(alias:!n,disabled:!f,index:b5ad2fd0-71da-11ef-9fe7-6784140e9cef,key:query,negate:!f,type:custom,value:'%7B%22wildcard%22:%7B%22kubernetes.labels.job-name%22:%7B%22value%22:%22sqlmesh*%22%7D%7D%7D'),query:(wildcard:(kubernetes.labels.job-name:(value:'sqlmesh*'))))),query:(language:kuery,query:''))",
                        }
                    ],
                }
            ],
        }

        try:
            response = requests.post(
                self.url,
                headers={"Content-Type": "application/json"},
                json=payload,
                timeout=10,
            )
            response.raise_for_status()
            print(f"Teams notification sent successfully: {status_value}")
        except Exception as e:
            print(f"Failed to send Teams notification: {e}")


gateways = {
    "trino_gateway": {
        "connection": {
            "type": "trino",
            "method": "ldap",
            "user": os.getenv("scoped_db_user"),
            "password": os.getenv("scoped_db_pass"),
            "host": os.getenv("TRINO_URL"),
            "catalog": os.getenv("catalog"),
            "http_scheme": "https",
            "port": 443,
            "verify": True,
            "concurrent_tasks": 4,
        },
        "state_connection": {
            "type": "postgres",
            "host": os.getenv("postgres_service"),
            "user": "postgres",
            "password": os.getenv("state_db_pass"),
            "port": 5432,
            "database": os.getenv("state_db"),
            "sslmode": "disable",
        },
    }
}

notification_targets = [
    TeamsWebhookNotificationTarget(
        url=os.getenv("TEAMS_WEBHOOK_URL"), notify_on=["audit_failure", "run_failure"]
    )
]

config = Config(
    project="repo_sqlmesh",
    gateways=gateways,
    default_gateway="trino_gateway",
    disable_anonymized_analytics=True,
    environment_ttl="in 30 days",
    notification_targets=notification_targets,
    model_defaults=ModelDefaultsConfig(dialect="trino"),
)
