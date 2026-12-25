-- DropIndex
DROP INDEX "ProductReview_productId_userId_key";

-- CreateIndex
CREATE INDEX "ProductReview_productId_userId_idx" ON "ProductReview"("productId", "userId");

-- CreateIndex
CREATE UNIQUE INDEX "ProductReview_orderId_productId_key" ON "ProductReview"("orderId", "productId");
