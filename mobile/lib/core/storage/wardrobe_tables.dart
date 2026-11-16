import 'package:drift/drift.dart';

@TableIndex(
  name: 'wardrobe_items_user_status',
  columns: {#userId, #status},
)
@TableIndex(
  name: 'wardrobe_items_user_category',
  columns: {#userId, #category},
)
@TableIndex(
  name: 'wardrobe_items_user_favorite',
  columns: {#userId, #isFavorite},
)
@TableIndex(
  name: 'wardrobe_items_user_created',
  columns: {#userId, #createdAt},
)
@TableIndex(
  name: 'wardrobe_items_user_last_worn',
  columns: {#userId, #lastWornAt},
)
class WardrobeItems extends Table {
  TextColumn get id => text()();

  TextColumn get userId => text()();

  TextColumn get name => text()();

  TextColumn get category => text()();

  TextColumn get subcategory => text().nullable()();

  TextColumn get primaryColor => text()();

  TextColumn get secondaryColor => text().nullable()();

  TextColumn get pattern => text()();

  TextColumn get material => text().nullable()();

  TextColumn get style => text().nullable()();

  IntColumn get formality => integer().nullable()();

  TextColumn get seasonsJson => text()();

  TextColumn get occasionsJson => text()();

  TextColumn get size => text().nullable()();

  TextColumn get brand => text().nullable()();

  TextColumn get purchasePrice => text().nullable()();

  TextColumn get currency => text()();

  DateTimeColumn get purchaseDate => dateTime().nullable()();

  BoolColumn get isFavorite =>
      boolean().withDefault(const Constant(false))();

  TextColumn get status => text()();

  IntColumn get wearCount =>
      integer().withDefault(const Constant(0))();

  DateTimeColumn get lastWornAt => dateTime().nullable()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get archivedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@TableIndex(
  name: 'wardrobe_item_images_item_primary_sort',
  columns: {#wardrobeItemId, #isPrimary, #sortOrder},
)
class WardrobeItemImages extends Table {
  TextColumn get id => text()();

  TextColumn get wardrobeItemId =>
      text().references(
        WardrobeItems,
        #id,
        onDelete: KeyAction.cascade,
      )();

  TextColumn get objectKey => text()();

  TextColumn get mimeType => text()();

  IntColumn get byteSize => integer()();

  IntColumn get width => integer()();

  IntColumn get height => integer()();

  TextColumn get checksumSha256 => text().nullable()();

  BoolColumn get isPrimary =>
      boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder =>
      integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'UNIQUE (wardrobe_item_id, object_key)',
  ];
}

@TableIndex(
  name: 'wear_history_item_worn',
  columns: {#wardrobeItemId, #wornAt},
)
@TableIndex(
  name: 'wear_history_worn',
  columns: {#wornAt},
)
class WearHistories extends Table {
  TextColumn get id => text()();

  TextColumn get wardrobeItemId =>
      text().references(
        WardrobeItems,
        #id,
        onDelete: KeyAction.cascade,
      )();

  DateTimeColumn get wornAt => dateTime()();

  TextColumn get occasion => text().nullable()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}