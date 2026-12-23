-- AlterTable
ALTER TABLE `units_of_measure` ADD COLUMN `allows_decimals` BOOLEAN NOT NULL DEFAULT false;

-- AlterTable
ALTER TABLE `users` ADD COLUMN `branch_id` INTEGER NULL;

-- CreateTable
CREATE TABLE `branches` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(100) NOT NULL,
    `mh_establishment_code` VARCHAR(4) NULL,
    `district_id` INTEGER NULL,
    `address` VARCHAR(255) NULL,
    `phone` VARCHAR(50) NULL,
    `is_active` BOOLEAN NOT NULL DEFAULT true,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    UNIQUE INDEX `branches_name_key`(`name`),
    UNIQUE INDEX `branches_mh_establishment_code_key`(`mh_establishment_code`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Sucursal inicial y asignación de los usuarios existentes
INSERT INTO `branches` (`name`) VALUES ('Casa Matriz');
UPDATE `users` SET `branch_id` = (SELECT `id` FROM `branches` WHERE `name` = 'Casa Matriz');

-- CreateTable
CREATE TABLE `products` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `code` VARCHAR(25) NOT NULL,
    `barcode` VARCHAR(50) NULL,
    `name` VARCHAR(200) NOT NULL,
    `model` VARCHAR(100) NULL,
    `description` TEXT NULL,
    `application` TEXT NULL,
    `equivalences` TEXT NULL,
    `item_type` ENUM('Goods', 'Service', 'Both') NOT NULL DEFAULT 'Goods',
    `category_id` INTEGER NOT NULL,
    `brand_id` INTEGER NULL,
    `tax_type` ENUM('Taxable', 'Exempt', 'NotSubject') NOT NULL DEFAULT 'Taxable',
    `tracks_lots` BOOLEAN NOT NULL DEFAULT false,
    `allows_decimals` BOOLEAN NOT NULL DEFAULT false,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3) NOT NULL,

    UNIQUE INDEX `products_code_key`(`code`),
    UNIQUE INDEX `products_barcode_key`(`barcode`),
    INDEX `products_name_idx`(`name`),
    INDEX `products_category_id_idx`(`category_id`),
    INDEX `products_brand_id_idx`(`brand_id`),
    FULLTEXT INDEX `products_name_model_equivalences_idx`(`name`, `model`, `equivalences`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `product_presentations` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `product_id` INTEGER NOT NULL,
    `kind` ENUM('Main', 'Detail') NOT NULL,
    `name` VARCHAR(50) NOT NULL,
    `unit_of_measure_id` INTEGER NOT NULL,
    `units_per_presentation` DECIMAL(12, 3) NOT NULL DEFAULT 1,
    `is_active` BOOLEAN NOT NULL DEFAULT true,

    INDEX `product_presentations_unit_of_measure_id_idx`(`unit_of_measure_id`),
    UNIQUE INDEX `product_presentations_product_id_kind_key`(`product_id`, `kind`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `branch_products` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `branch_id` INTEGER NOT NULL,
    `product_id` INTEGER NOT NULL,
    `stock` DECIMAL(14, 4) NOT NULL DEFAULT 0,
    `average_cost` DECIMAL(14, 6) NOT NULL DEFAULT 0,
    `previous_cost` DECIMAL(14, 6) NOT NULL DEFAULT 0,
    `last_purchase_cost` DECIMAL(14, 6) NULL,
    `min_stock` DECIMAL(14, 4) NOT NULL DEFAULT 0,
    `location` VARCHAR(100) NULL,
    `is_active` BOOLEAN NOT NULL DEFAULT true,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `updated_at` DATETIME(3) NOT NULL,

    INDEX `branch_products_branch_id_is_active_idx`(`branch_id`, `is_active`),
    INDEX `branch_products_product_id_idx`(`product_id`),
    UNIQUE INDEX `branch_products_branch_id_product_id_key`(`branch_id`, `product_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `branch_product_prices` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `branch_product_id` INTEGER NOT NULL,
    `presentation_id` INTEGER NOT NULL,
    `public_price` DECIMAL(12, 4) NOT NULL,
    `suggested_price` DECIMAL(12, 4) NULL,
    `special_discount_percent` DECIMAL(5, 2) NOT NULL DEFAULT 0,
    `margin_percent` DECIMAL(7, 2) NULL,
    `updated_at` DATETIME(3) NOT NULL,

    INDEX `branch_product_prices_presentation_id_idx`(`presentation_id`),
    UNIQUE INDEX `branch_product_prices_branch_product_id_presentation_id_key`(`branch_product_id`, `presentation_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `product_lots` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `branch_id` INTEGER NOT NULL,
    `product_id` INTEGER NOT NULL,
    `lot_number` VARCHAR(50) NOT NULL,
    `manufactured_at` DATE NULL,
    `expires_at` DATE NULL,
    `initial_quantity` DECIMAL(14, 4) NOT NULL,
    `quantity` DECIMAL(14, 4) NOT NULL,
    `received_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `product_lots_branch_id_product_id_expires_at_idx`(`branch_id`, `product_id`, `expires_at`),
    INDEX `product_lots_product_id_idx`(`product_id`),
    UNIQUE INDEX `product_lots_branch_id_product_id_lot_number_key`(`branch_id`, `product_id`, `lot_number`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `inventory_reasons` (
    `id` INTEGER NOT NULL,
    `code` VARCHAR(40) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `direction` ENUM('In', 'Out') NULL,
    `requires_supplier` BOOLEAN NOT NULL DEFAULT false,
    `requires_lot` BOOLEAN NOT NULL DEFAULT false,
    `is_manual` BOOLEAN NOT NULL DEFAULT true,

    UNIQUE INDEX `inventory_reasons_code_key`(`code`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `inventory_movements` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `branch_id` INTEGER NOT NULL,
    `reason_id` INTEGER NOT NULL,
    `direction` ENUM('In', 'Out') NOT NULL,
    `movement_date` DATE NOT NULL,
    `user_id` INTEGER NOT NULL,
    `supplier_id` INTEGER NULL,
    `comment` VARCHAR(500) NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `inventory_movements_branch_id_movement_date_idx`(`branch_id`, `movement_date`),
    INDEX `inventory_movements_reason_id_idx`(`reason_id`),
    INDEX `inventory_movements_user_id_idx`(`user_id`),
    INDEX `inventory_movements_supplier_id_idx`(`supplier_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `inventory_movement_items` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `movement_id` INTEGER NOT NULL,
    `branch_id` INTEGER NOT NULL,
    `product_id` INTEGER NOT NULL,
    `presentation_id` INTEGER NOT NULL,
    `lot_id` INTEGER NULL,
    `quantity` DECIMAL(14, 4) NOT NULL,
    `units_per_presentation` DECIMAL(12, 3) NOT NULL,
    `base_quantity` DECIMAL(14, 4) NOT NULL,
    `unit_cost` DECIMAL(14, 6) NOT NULL,
    `stock_after` DECIMAL(14, 4) NOT NULL,

    INDEX `inventory_movement_items_branch_id_product_id_id_idx`(`branch_id`, `product_id`, `id`),
    INDEX `inventory_movement_items_movement_id_idx`(`movement_id`),
    INDEX `inventory_movement_items_product_id_idx`(`product_id`),
    INDEX `inventory_movement_items_presentation_id_idx`(`presentation_id`),
    INDEX `inventory_movement_items_lot_id_idx`(`lot_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateTable
CREATE TABLE `audit_logs` (
    `id` INTEGER NOT NULL AUTO_INCREMENT,
    `user_id` INTEGER NOT NULL,
    `branch_id` INTEGER NULL,
    `action` ENUM('Create', 'Update', 'Delete', 'Deactivate', 'Reactivate') NOT NULL,
    `entity` VARCHAR(50) NOT NULL,
    `entity_id` INTEGER NOT NULL,
    `summary` VARCHAR(255) NOT NULL,
    `data` JSON NULL,
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),

    INDEX `audit_logs_entity_entity_id_idx`(`entity`, `entity_id`),
    INDEX `audit_logs_user_id_created_at_idx`(`user_id`, `created_at`),
    INDEX `audit_logs_created_at_idx`(`created_at`),
    INDEX `audit_logs_branch_id_idx`(`branch_id`),
    PRIMARY KEY (`id`)
) DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- CreateIndex
CREATE INDEX `users_branch_id_idx` ON `users`(`branch_id`);

-- AddForeignKey
ALTER TABLE `users` ADD CONSTRAINT `users_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `branches` ADD CONSTRAINT `branches_district_id_fkey` FOREIGN KEY (`district_id`) REFERENCES `districts`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `products` ADD CONSTRAINT `products_category_id_fkey` FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `products` ADD CONSTRAINT `products_brand_id_fkey` FOREIGN KEY (`brand_id`) REFERENCES `brands`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `product_presentations` ADD CONSTRAINT `product_presentations_product_id_fkey` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `product_presentations` ADD CONSTRAINT `product_presentations_unit_of_measure_id_fkey` FOREIGN KEY (`unit_of_measure_id`) REFERENCES `units_of_measure`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `branch_products` ADD CONSTRAINT `branch_products_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `branch_products` ADD CONSTRAINT `branch_products_product_id_fkey` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `branch_product_prices` ADD CONSTRAINT `branch_product_prices_branch_product_id_fkey` FOREIGN KEY (`branch_product_id`) REFERENCES `branch_products`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `branch_product_prices` ADD CONSTRAINT `branch_product_prices_presentation_id_fkey` FOREIGN KEY (`presentation_id`) REFERENCES `product_presentations`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `product_lots` ADD CONSTRAINT `product_lots_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `product_lots` ADD CONSTRAINT `product_lots_product_id_fkey` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movements` ADD CONSTRAINT `inventory_movements_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movements` ADD CONSTRAINT `inventory_movements_reason_id_fkey` FOREIGN KEY (`reason_id`) REFERENCES `inventory_reasons`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movements` ADD CONSTRAINT `inventory_movements_user_id_fkey` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movements` ADD CONSTRAINT `inventory_movements_supplier_id_fkey` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movement_items` ADD CONSTRAINT `inventory_movement_items_movement_id_fkey` FOREIGN KEY (`movement_id`) REFERENCES `inventory_movements`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movement_items` ADD CONSTRAINT `inventory_movement_items_product_id_fkey` FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movement_items` ADD CONSTRAINT `inventory_movement_items_presentation_id_fkey` FOREIGN KEY (`presentation_id`) REFERENCES `product_presentations`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `inventory_movement_items` ADD CONSTRAINT `inventory_movement_items_lot_id_fkey` FOREIGN KEY (`lot_id`) REFERENCES `product_lots`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `audit_logs` ADD CONSTRAINT `audit_logs_user_id_fkey` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE `audit_logs` ADD CONSTRAINT `audit_logs_branch_id_fkey` FOREIGN KEY (`branch_id`) REFERENCES `branches`(`id`) ON DELETE RESTRICT ON UPDATE CASCADE;



-- Existencia y cantidad de lote nunca negativas (Prisma no maneja CHECK: se agregan a mano)
ALTER TABLE `branch_products` ADD CONSTRAINT `branch_products_stock_check` CHECK (`stock` >= 0);
ALTER TABLE `product_lots` ADD CONSTRAINT `product_lots_quantity_check` CHECK (`quantity` >= 0);