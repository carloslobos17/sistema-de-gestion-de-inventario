// prisma/seeds/inventoryReasons.seed.ts
// Catálogo fijo de motivos de movimiento de inventario (el "por qué" de cada línea del kárdex).
import { PrismaClient, InventoryDirection } from '@prisma/client';

type ReasonSeed = {
    id: number;
    code: string;
    name: string;
    direction: InventoryDirection | null; // null = el usuario elige ingreso o egreso
    requires_supplier: boolean;
    requires_lot: boolean; // solo aplica si el producto maneja lotes
    is_manual: boolean; // false = solo lo generan otros módulos
};

// Los id son fijos: el código del backend los usa. Nunca renumerar; para uno nuevo, usar el siguiente id libre.
const REASONS: ReasonSeed[] = [
    // Generados por otros módulos (no aparecen en "Nuevo movimiento")
    { id: 1, code: 'INITIAL_STOCK', name: 'Inventario inicial', direction: 'In', requires_supplier: false, requires_lot: false, is_manual: false },
    { id: 2, code: 'PURCHASE', name: 'Compra', direction: 'In', requires_supplier: true, requires_lot: false, is_manual: false },
    { id: 3, code: 'SALE', name: 'Venta', direction: 'Out', requires_supplier: false, requires_lot: false, is_manual: false },
    // Se activa (is_manual: true) cuando exista el módulo de Compras: necesita la compra de origen
    { id: 4, code: 'SUPPLIER_RETURN', name: 'Devolución a proveedor', direction: 'Out', requires_supplier: true, requires_lot: false, is_manual: false },

    // Manuales (formulario "Nuevo movimiento")
    { id: 10, code: 'ADJUSTMENT', name: 'Ajuste por conteo físico', direction: null, requires_supplier: false, requires_lot: false, is_manual: true },
    { id: 11, code: 'EXPIRY_WRITE_OFF', name: 'Retiro por vencimiento', direction: 'Out', requires_supplier: false, requires_lot: true, is_manual: true },
    { id: 12, code: 'DAMAGE_WRITE_OFF', name: 'Retiro por daño', direction: 'Out', requires_supplier: false, requires_lot: true, is_manual: true },
    { id: 13, code: 'LOSS', name: 'Pérdida o robo', direction: 'Out', requires_supplier: false, requires_lot: false, is_manual: true },
    { id: 14, code: 'INTERNAL_USE', name: 'Consumo interno', direction: 'Out', requires_supplier: false, requires_lot: false, is_manual: true },
    { id: 15, code: 'DONATION', name: 'Donación u obsequio', direction: 'Out', requires_supplier: false, requires_lot: false, is_manual: true },
    { id: 16, code: 'OTHER_IN', name: 'Otro ingreso', direction: 'In', requires_supplier: false, requires_lot: false, is_manual: true }
];

export async function seedInventoryReasons(prisma: PrismaClient): Promise<void> {
    // Es un catálogo nuestro: "update" deja la base igual a esta lista (cambiar aquí y volver a correr el seed)
    for (const { id, ...data } of REASONS) {
        await prisma.inventoryReason.upsert({
            where: { id },
            update: data,
            create: { id, ...data }
        });
    }
    console.log(`✔ Motivos de inventario: ${REASONS.length} registros`);
}