/*
  Warnings:

  - Made the column `total` on table `pedido` required. This step will fail if there are existing NULL values in that column.
  - Made the column `subtotal` on table `pedido_item` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterTable
ALTER TABLE "pedido" ALTER COLUMN "total" SET NOT NULL;

-- AlterTable
ALTER TABLE "pedido_item" ALTER COLUMN "subtotal" SET NOT NULL;
