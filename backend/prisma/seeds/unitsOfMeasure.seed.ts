// prisma/seeds/unitsOfMeasure.seed.ts
// Catálogo CAT-014 "Unidad de Medida" del Ministerio de Hacienda (DTE). El id ES el código oficial.
// Usa upsert: se puede correr las veces que sea sin duplicar; si Hacienda cambia un nombre, se actualiza.
// allows_decimals es dato nuestro: true = se puede vender en fracciones (2.5 metros). El producto lo toma como valor inicial.
import type { PrismaClient } from '@prisma/client';

const UNITS_OF_MEASURE = [
    // Longitud
    { id: 1, name: 'Metro', allows_decimals: true },
    { id: 2, name: 'Yarda', allows_decimals: true },
    { id: 6, name: 'Milímetro', allows_decimals: true },
    // Área
    { id: 9, name: 'Kilómetro cuadrado', allows_decimals: true },
    { id: 10, name: 'Hectárea', allows_decimals: true },
    { id: 13, name: 'Metro cuadrado', allows_decimals: true },
    { id: 15, name: 'Vara cuadrada', allows_decimals: true },
    // Volumen
    { id: 18, name: 'Metro cúbico', allows_decimals: true },
    { id: 20, name: 'Barril', allows_decimals: true },
    { id: 22, name: 'Galón', allows_decimals: true },
    { id: 23, name: 'Litro', allows_decimals: true },
    { id: 24, name: 'Botella', allows_decimals: false },
    { id: 26, name: 'Mililitro', allows_decimals: true },
    // Peso
    { id: 30, name: 'Tonelada', allows_decimals: true },
    { id: 32, name: 'Quintal', allows_decimals: true },
    { id: 33, name: 'Arroba', allows_decimals: true },
    { id: 34, name: 'Kilogramo', allows_decimals: true },
    { id: 36, name: 'Libra', allows_decimals: true },
    { id: 37, name: 'Onza troy', allows_decimals: true },
    { id: 38, name: 'Onza', allows_decimals: true },
    { id: 39, name: 'Gramo', allows_decimals: true },
    { id: 40, name: 'Miligramo', allows_decimals: true },
    // Energía y electricidad
    { id: 42, name: 'Megawatt', allows_decimals: false },
    { id: 43, name: 'Kilowatt', allows_decimals: false },
    { id: 44, name: 'Watt', allows_decimals: false },
    { id: 45, name: 'Megavoltio-amperio', allows_decimals: false },
    { id: 46, name: 'Kilovoltio-amperio', allows_decimals: false },
    { id: 47, name: 'Voltio-amperio', allows_decimals: false },
    { id: 49, name: 'Gigawatt-hora', allows_decimals: false },
    { id: 50, name: 'Megawatt-hora', allows_decimals: false },
    { id: 51, name: 'Kilowatt-hora', allows_decimals: false },
    { id: 52, name: 'Watt-hora', allows_decimals: false },
    { id: 53, name: 'Kilovoltio', allows_decimals: false },
    { id: 54, name: 'Voltio', allows_decimals: false },
    // Conteo
    { id: 55, name: 'Millar', allows_decimals: false },
    { id: 56, name: 'Medio millar', allows_decimals: false },
    { id: 57, name: 'Ciento', allows_decimals: false },
    { id: 58, name: 'Docena', allows_decimals: false },
    { id: 59, name: 'Unidad', allows_decimals: false },
    { id: 99, name: 'Otra', allows_decimals: false },
];

export async function seedUnitsOfMeasure(prisma: PrismaClient): Promise<void> {
    await prisma.$transaction(
        UNITS_OF_MEASURE.map((unit) =>
            prisma.unitOfMeasure.upsert({
                where: { id: unit.id },
                update: { name: unit.name, allows_decimals: unit.allows_decimals },
                create: unit
            })
        )
    );

    const withDecimals = UNITS_OF_MEASURE.filter((unit) => unit.allows_decimals).length;
    console.log(`✔ Unidades de medida: ${UNITS_OF_MEASURE.length} registros (${withDecimals} con decimales)`);
}