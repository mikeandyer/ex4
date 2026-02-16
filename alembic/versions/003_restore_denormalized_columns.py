"""restore_denormalized_columns

Revision ID: 003
Revises: 002
Create Date: 2026-02-13 10:00:00.000000

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '003'
down_revision: Union[str, None] = '002'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column('websites', sa.Column('current_step', sa.String(), nullable=True))
    op.add_column('websites', sa.Column('progress_percentage', sa.Integer(), server_default='0', nullable=False))
    op.add_column('websites', sa.Column('deployment_started_at', sa.DateTime(), nullable=True))
    op.add_column('websites', sa.Column('deployment_completed_at', sa.DateTime(), nullable=True))
    op.add_column('website_logs', sa.Column('step', sa.Integer(), nullable=True))
    op.add_column('website_logs', sa.Column('status', sa.String(), nullable=True))


def downgrade() -> None:
    op.drop_column('website_logs', 'status')
    op.drop_column('website_logs', 'step')
    op.drop_column('websites', 'deployment_completed_at')
    op.drop_column('websites', 'deployment_started_at')
    op.drop_column('websites', 'progress_percentage')
    op.drop_column('websites', 'current_step')
