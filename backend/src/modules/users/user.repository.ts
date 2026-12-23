// src/modules/users/user.repository.ts
import { RevokeReason } from '@prisma/client';
import { prisma } from '../../config/db';
import { getSkip, toPaginationMeta } from '../../utils/pagination';
import type { PaginatedResult, PaginationParams } from '../../types/pagination.types';
import type {
    UserWithCredentials,
    UserListed,
    CreateUserData,
    UpdateUserData,
    UserFilters
} from './user.types';

// Tipo del "where" de Prisma para usuarios, sacado de tu propio cliente (no necesita importar Prisma)
type UserWhere = NonNullable<NonNullable<Parameters<typeof prisma.user.findMany>[0]>['where']>;

// Campos públicos del usuario (nunca incluye password_hash)
const USER_SELECT = {
    id: true,
    role_id: true,
    username: true,
    first_name: true,
    last_name: true,
    is_active: true,
    created_at: true
} as const;

// Los mismos campos + el nombre del rol
const USER_WITH_ROLE_SELECT = {
    ...USER_SELECT,
    role: { select: { name: true } }
} as const;

// Convierte { role: { name: 'Admin' } } en { role: 'Admin' }
function flattenRole<T extends { role: { name: string } }>(row: T) {
    const { role, ...user } = row;
    return { ...user, role: role.name };
}

export class UserRepository {
    // Buscar un usuario activo por su username para el login.
    // Trae también los permisos de su rol para enviarlos al frontend.
    async findByUsername(username: string): Promise<UserWithCredentials | null> {
        const row = await prisma.user.findUnique({
            where: {
                username,
                is_active: true
            },
            select: {
                ...USER_SELECT,
                password_hash: true,
                role: { select: { name: true, can_manage_structure: true } }
            }
        });

        if (!row) return null;

        const { role, ...user } = row;
        return { ...user, role: role.name, can_manage_structure: role.can_manage_structure };
    }

    async findById(id: number): Promise<UserListed | null> {
        const row = await prisma.user.findUnique({
            where: { id },
            select: USER_WITH_ROLE_SELECT
        });

        return row ? flattenRole(row) : null;
    }

    // excludeId permite ignorar al propio usuario al editar (puede "cambiar" a su mismo username)
    async existsByUsername(username: string, excludeId?: number): Promise<boolean> {
        const user = await prisma.user.findUnique({
            where: { username },
            select: { id: true }
        });
        return user !== null && user.id !== excludeId;
    }

    // Por ahora todo usuario nuevo queda en la sucursal principal (la activa más antigua: Casa Matriz).
    // Cuando haya varias sucursales, el formulario enviará la sucursal elegida.
    async create(data: CreateUserData): Promise<UserListed> {
        const branch = await prisma.branch.findFirst({
            where: { is_active: true },
            orderBy: { id: 'asc' },
            select: { id: true }
        });
        if (!branch) throw new Error('No hay ninguna sucursal activa para asignar al usuario');

        const row = await prisma.user.create({
            data: { ...data, branch_id: branch.id },
            select: USER_WITH_ROLE_SELECT
        });

        return flattenRole(row);
    }

    async update(id: number, data: UpdateUserData): Promise<UserListed> {
        const row = await prisma.user.update({
            where: { id },
            data,
            select: USER_WITH_ROLE_SELECT
        });

        return flattenRole(row);
    }

    // Borrado lógico: desactiva al usuario y cierra todas sus sesiones en una sola transacción
    async deactivate(id: number): Promise<void> {
        await prisma.$transaction([
            prisma.user.update({
                where: { id },
                data: { is_active: false }
            }),
            // Solo las sesiones abiertas: las ya cerradas conservan su fecha de cierre
            prisma.refreshToken.updateMany({
                where: { user_id: id, revoked_at: null },
                data: { revoked_at: new Date(), revoked_reason: RevokeReason.SECURITY }
            })
        ]);
    }

    // Una página del listado + el total. Usa el índice (is_active, created_at).
    async findPage(filters: UserFilters, pagination: PaginationParams): Promise<PaginatedResult<UserListed>> {
        const where: UserWhere = {};

        // Activos / inactivos (si no se envía, trae todos)
        if (filters.is_active !== undefined) {
            where.is_active = filters.is_active;
        }

        // Por rol
        if (filters.role_id) {
            where.role_id = filters.role_id;
        }

        // Búsqueda por texto. Se separa por palabras para que "ana lopez" encuentre
        // a first_name "Ana" + last_name "López": cada palabra debe aparecer en algún campo.
        if (filters.search) {
            const words = filters.search.split(/\s+/).filter(Boolean);

            where.AND = words.map((word) => ({
                OR: [
                    { username: { contains: word } },
                    { first_name: { contains: word } },
                    { last_name: { contains: word } }
                ]
            }));
        }

        // Las dos consultas en una transacción para que el total cuadre con los datos.
        // El id desempata a los usuarios creados en el mismo instante (así no se repiten entre páginas).
        const [rows, total] = await prisma.$transaction([
            prisma.user.findMany({
                where,
                select: USER_WITH_ROLE_SELECT,
                orderBy: [{ created_at: 'desc' }, { id: 'desc' }],
                skip: getSkip(pagination),
                take: pagination.limit
            }),
            prisma.user.count({ where })
        ]);

        return { data: rows.map(flattenRole), meta: toPaginationMeta(pagination, total) };
    }
}
