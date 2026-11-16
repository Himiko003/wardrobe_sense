-- CreateEnum
CREATE TYPE "WardrobeCategory" AS ENUM ('TOPS', 'BOTTOMS', 'OUTERWEAR', 'FOOTWEAR', 'ACCESSORIES');

-- CreateEnum
CREATE TYPE "WardrobeItemStatus" AS ENUM ('ACTIVE', 'UNAVAILABLE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "WardrobePattern" AS ENUM ('SOLID', 'STRIPED', 'CHECKED', 'PLAID', 'GRAPHIC', 'FLORAL', 'CAMOUFLAGE', 'ABSTRACT', 'COLORBLOCK', 'OTHER');

-- CreateEnum
CREATE TYPE "WardrobeStyle" AS ENUM ('CASUAL', 'SMART_CASUAL', 'FORMAL', 'STREETWEAR', 'SPORTY', 'MINIMAL', 'VINTAGE', 'WORKWEAR', 'PREPPY', 'OTHER');

-- CreateEnum
CREATE TYPE "WardrobeSeason" AS ENUM ('ALL_SEASON', 'SPRING', 'SUMMER', 'AUTUMN', 'WINTER');

-- CreateEnum
CREATE TYPE "WardrobeOccasion" AS ENUM ('CAMPUS', 'CASUAL', 'WORK', 'DINNER', 'FORMAL_EVENT', 'PARTY', 'SPORT', 'TRAVEL', 'OUTDOOR', 'DAILY', 'OTHER');

-- CreateTable
CREATE TABLE "WardrobeItem" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "category" "WardrobeCategory" NOT NULL,
    "subcategory" VARCHAR(80),
    "primaryColor" VARCHAR(80) NOT NULL,
    "secondaryColor" VARCHAR(80),
    "pattern" "WardrobePattern" NOT NULL DEFAULT 'SOLID',
    "material" VARCHAR(80),
    "style" "WardrobeStyle",
    "formality" INTEGER,
    "seasons" "WardrobeSeason"[],
    "occasions" "WardrobeOccasion"[],
    "size" VARCHAR(40),
    "brand" VARCHAR(120),
    "purchasePrice" DECIMAL(12,2),
    "currency" CHAR(3) NOT NULL DEFAULT 'IDR',
    "purchaseDate" TIMESTAMP(3),
    "isFavorite" BOOLEAN NOT NULL DEFAULT false,
    "status" "WardrobeItemStatus" NOT NULL DEFAULT 'ACTIVE',
    "wearCount" INTEGER NOT NULL DEFAULT 0,
    "lastWornAt" TIMESTAMP(3),
    "notes" TEXT,
    "archivedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WardrobeItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WardrobeItemImage" (
    "id" UUID NOT NULL,
    "wardrobeItemId" UUID NOT NULL,
    "objectKey" VARCHAR(512) NOT NULL,
    "mimeType" VARCHAR(100) NOT NULL,
    "byteSize" INTEGER NOT NULL,
    "width" INTEGER NOT NULL,
    "height" INTEGER NOT NULL,
    "checksumSha256" CHAR(64),
    "isPrimary" BOOLEAN NOT NULL DEFAULT false,
    "sortOrder" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WardrobeItemImage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WearHistory" (
    "id" UUID NOT NULL,
    "wardrobeItemId" UUID NOT NULL,
    "wornAt" TIMESTAMP(3) NOT NULL,
    "occasion" "WardrobeOccasion",
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "WearHistory_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "WardrobeItem_userId_status_idx" ON "WardrobeItem"("userId", "status");

-- CreateIndex
CREATE INDEX "WardrobeItem_userId_category_idx" ON "WardrobeItem"("userId", "category");

-- CreateIndex
CREATE INDEX "WardrobeItem_userId_isFavorite_idx" ON "WardrobeItem"("userId", "isFavorite");

-- CreateIndex
CREATE INDEX "WardrobeItem_userId_createdAt_idx" ON "WardrobeItem"("userId", "createdAt");

-- CreateIndex
CREATE INDEX "WardrobeItem_userId_lastWornAt_idx" ON "WardrobeItem"("userId", "lastWornAt");

-- CreateIndex
CREATE INDEX "WardrobeItemImage_wardrobeItemId_isPrimary_sortOrder_idx" ON "WardrobeItemImage"("wardrobeItemId", "isPrimary", "sortOrder");

-- CreateIndex
CREATE UNIQUE INDEX "WardrobeItemImage_wardrobeItemId_objectKey_key" ON "WardrobeItemImage"("wardrobeItemId", "objectKey");

-- CreateIndex
CREATE INDEX "WearHistory_wardrobeItemId_wornAt_idx" ON "WearHistory"("wardrobeItemId", "wornAt");

-- CreateIndex
CREATE INDEX "WearHistory_wornAt_idx" ON "WearHistory"("wornAt");

-- AddForeignKey
ALTER TABLE "WardrobeItem" ADD CONSTRAINT "WardrobeItem_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WardrobeItemImage" ADD CONSTRAINT "WardrobeItemImage_wardrobeItemId_fkey" FOREIGN KEY ("wardrobeItemId") REFERENCES "WardrobeItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WearHistory" ADD CONSTRAINT "WearHistory_wardrobeItemId_fkey" FOREIGN KEY ("wardrobeItemId") REFERENCES "WardrobeItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;
