-- CreateTable
CREATE TABLE "Outfit" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "name" VARCHAR(160),
    "signature" VARCHAR(512) NOT NULL,
    "score" DOUBLE PRECISION,
    "matchPercentages" JSONB,
    "explanation" TEXT,
    "occasion" "WardrobeOccasion",
    "style" "WardrobeStyle",
    "isFavorite" BOOLEAN NOT NULL DEFAULT false,
    "wearCount" INTEGER NOT NULL DEFAULT 0,
    "lastWornAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Outfit_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OutfitItem" (
    "id" UUID NOT NULL,
    "outfitId" UUID NOT NULL,
    "wardrobeItemId" UUID NOT NULL,
    "slot" "WardrobeCategory" NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "OutfitItem_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OutfitWearHistory" (
    "id" UUID NOT NULL,
    "outfitId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "wornAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "occasion" "WardrobeOccasion",
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "OutfitWearHistory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserStylePreference" (
    "id" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "preferredStyles" "WardrobeStyle"[],
    "preferredColors" VARCHAR(50)[],
    "occasions" "WardrobeOccasion"[],
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserStylePreference_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "Outfit_userId_isFavorite_idx" ON "Outfit"("userId", "isFavorite");

-- CreateIndex
CREATE INDEX "Outfit_userId_signature_idx" ON "Outfit"("userId", "signature");

-- CreateIndex
CREATE INDEX "Outfit_userId_lastWornAt_idx" ON "Outfit"("userId", "lastWornAt");

-- CreateIndex
CREATE INDEX "OutfitItem_outfitId_idx" ON "OutfitItem"("outfitId");

-- CreateIndex
CREATE INDEX "OutfitItem_wardrobeItemId_idx" ON "OutfitItem"("wardrobeItemId");

-- CreateIndex
CREATE UNIQUE INDEX "OutfitItem_outfitId_wardrobeItemId_key" ON "OutfitItem"("outfitId", "wardrobeItemId");

-- CreateIndex
CREATE INDEX "OutfitWearHistory_outfitId_wornAt_idx" ON "OutfitWearHistory"("outfitId", "wornAt");

-- CreateIndex
CREATE INDEX "OutfitWearHistory_userId_wornAt_idx" ON "OutfitWearHistory"("userId", "wornAt");

-- CreateIndex
CREATE UNIQUE INDEX "UserStylePreference_userId_key" ON "UserStylePreference"("userId");

-- AddForeignKey
ALTER TABLE "Outfit" ADD CONSTRAINT "Outfit_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OutfitItem" ADD CONSTRAINT "OutfitItem_outfitId_fkey" FOREIGN KEY ("outfitId") REFERENCES "Outfit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OutfitItem" ADD CONSTRAINT "OutfitItem_wardrobeItemId_fkey" FOREIGN KEY ("wardrobeItemId") REFERENCES "WardrobeItem"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OutfitWearHistory" ADD CONSTRAINT "OutfitWearHistory_outfitId_fkey" FOREIGN KEY ("outfitId") REFERENCES "Outfit"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OutfitWearHistory" ADD CONSTRAINT "OutfitWearHistory_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserStylePreference" ADD CONSTRAINT "UserStylePreference_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
