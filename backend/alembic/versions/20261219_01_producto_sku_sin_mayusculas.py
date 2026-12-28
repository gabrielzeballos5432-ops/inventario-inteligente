"""codigo propio (sku) unico sin distinguir mayusculas

La venta busca el producto por su codigo sin distinguir mayusculas, pero la
columna solo era UNIQUE tal cual: se podian crear "IGR-60" e "igr-60" y la
venta siempre tomaba el primero. El indice sobre lower(sku) lo impide.
"""

from alembic import op

revision = "20261219_01"
down_revision = "20261114_01"
branch_labels = None
depends_on = None


def upgrade() -> None:
    # create_all (al arrancar el backend) puede haber creado ya el indice.
    op.execute(
        "CREATE UNIQUE INDEX IF NOT EXISTS uq_producto_sku_lower "
        "ON producto (lower(sku))"
    )


def downgrade() -> None:
    op.execute("DROP INDEX IF EXISTS uq_producto_sku_lower")
