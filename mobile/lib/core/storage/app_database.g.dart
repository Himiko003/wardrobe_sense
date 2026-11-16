// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WardrobeItemsTable extends WardrobeItems
    with TableInfo<$WardrobeItemsTable, WardrobeItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WardrobeItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subcategoryMeta = const VerificationMeta(
    'subcategory',
  );
  @override
  late final GeneratedColumn<String> subcategory = GeneratedColumn<String>(
    'subcategory',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _primaryColorMeta = const VerificationMeta(
    'primaryColor',
  );
  @override
  late final GeneratedColumn<String> primaryColor = GeneratedColumn<String>(
    'primary_color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryColorMeta = const VerificationMeta(
    'secondaryColor',
  );
  @override
  late final GeneratedColumn<String> secondaryColor = GeneratedColumn<String>(
    'secondary_color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patternMeta = const VerificationMeta(
    'pattern',
  );
  @override
  late final GeneratedColumn<String> pattern = GeneratedColumn<String>(
    'pattern',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _styleMeta = const VerificationMeta('style');
  @override
  late final GeneratedColumn<String> style = GeneratedColumn<String>(
    'style',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formalityMeta = const VerificationMeta(
    'formality',
  );
  @override
  late final GeneratedColumn<int> formality = GeneratedColumn<int>(
    'formality',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonsJsonMeta = const VerificationMeta(
    'seasonsJson',
  );
  @override
  late final GeneratedColumn<String> seasonsJson = GeneratedColumn<String>(
    'seasons_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occasionsJsonMeta = const VerificationMeta(
    'occasionsJson',
  );
  @override
  late final GeneratedColumn<String> occasionsJson = GeneratedColumn<String>(
    'occasions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<String> size = GeneratedColumn<String>(
    'size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchasePriceMeta = const VerificationMeta(
    'purchasePrice',
  );
  @override
  late final GeneratedColumn<String> purchasePrice = GeneratedColumn<String>(
    'purchase_price',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wearCountMeta = const VerificationMeta(
    'wearCount',
  );
  @override
  late final GeneratedColumn<int> wearCount = GeneratedColumn<int>(
    'wear_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastWornAtMeta = const VerificationMeta(
    'lastWornAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWornAt = GeneratedColumn<DateTime>(
    'last_worn_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtMeta = const VerificationMeta(
    'archivedAt',
  );
  @override
  late final GeneratedColumn<DateTime> archivedAt = GeneratedColumn<DateTime>(
    'archived_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    category,
    subcategory,
    primaryColor,
    secondaryColor,
    pattern,
    material,
    style,
    formality,
    seasonsJson,
    occasionsJson,
    size,
    brand,
    purchasePrice,
    currency,
    purchaseDate,
    isFavorite,
    status,
    wearCount,
    lastWornAt,
    notes,
    archivedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wardrobe_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<WardrobeItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('subcategory')) {
      context.handle(
        _subcategoryMeta,
        subcategory.isAcceptableOrUnknown(
          data['subcategory']!,
          _subcategoryMeta,
        ),
      );
    }
    if (data.containsKey('primary_color')) {
      context.handle(
        _primaryColorMeta,
        primaryColor.isAcceptableOrUnknown(
          data['primary_color']!,
          _primaryColorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryColorMeta);
    }
    if (data.containsKey('secondary_color')) {
      context.handle(
        _secondaryColorMeta,
        secondaryColor.isAcceptableOrUnknown(
          data['secondary_color']!,
          _secondaryColorMeta,
        ),
      );
    }
    if (data.containsKey('pattern')) {
      context.handle(
        _patternMeta,
        pattern.isAcceptableOrUnknown(data['pattern']!, _patternMeta),
      );
    } else if (isInserting) {
      context.missing(_patternMeta);
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    }
    if (data.containsKey('style')) {
      context.handle(
        _styleMeta,
        style.isAcceptableOrUnknown(data['style']!, _styleMeta),
      );
    }
    if (data.containsKey('formality')) {
      context.handle(
        _formalityMeta,
        formality.isAcceptableOrUnknown(data['formality']!, _formalityMeta),
      );
    }
    if (data.containsKey('seasons_json')) {
      context.handle(
        _seasonsJsonMeta,
        seasonsJson.isAcceptableOrUnknown(
          data['seasons_json']!,
          _seasonsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonsJsonMeta);
    }
    if (data.containsKey('occasions_json')) {
      context.handle(
        _occasionsJsonMeta,
        occasionsJson.isAcceptableOrUnknown(
          data['occasions_json']!,
          _occasionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occasionsJsonMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('purchase_price')) {
      context.handle(
        _purchasePriceMeta,
        purchasePrice.isAcceptableOrUnknown(
          data['purchase_price']!,
          _purchasePriceMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('wear_count')) {
      context.handle(
        _wearCountMeta,
        wearCount.isAcceptableOrUnknown(data['wear_count']!, _wearCountMeta),
      );
    }
    if (data.containsKey('last_worn_at')) {
      context.handle(
        _lastWornAtMeta,
        lastWornAt.isAcceptableOrUnknown(
          data['last_worn_at']!,
          _lastWornAtMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('archived_at')) {
      context.handle(
        _archivedAtMeta,
        archivedAt.isAcceptableOrUnknown(data['archived_at']!, _archivedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WardrobeItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WardrobeItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      subcategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory'],
      ),
      primaryColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_color'],
      )!,
      secondaryColor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_color'],
      ),
      pattern: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pattern'],
      )!,
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      ),
      style: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}style'],
      ),
      formality: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}formality'],
      ),
      seasonsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seasons_json'],
      )!,
      occasionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasions_json'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size'],
      ),
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      purchasePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}purchase_price'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchase_date'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      wearCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wear_count'],
      )!,
      lastWornAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_worn_at'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      archivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}archived_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WardrobeItemsTable createAlias(String alias) {
    return $WardrobeItemsTable(attachedDatabase, alias);
  }
}

class WardrobeItem extends DataClass implements Insertable<WardrobeItem> {
  final String id;
  final String userId;
  final String name;
  final String category;
  final String? subcategory;
  final String primaryColor;
  final String? secondaryColor;
  final String pattern;
  final String? material;
  final String? style;
  final int? formality;
  final String seasonsJson;
  final String occasionsJson;
  final String? size;
  final String? brand;
  final String? purchasePrice;
  final String currency;
  final DateTime? purchaseDate;
  final bool isFavorite;
  final String status;
  final int wearCount;
  final DateTime? lastWornAt;
  final String? notes;
  final DateTime? archivedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WardrobeItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    this.subcategory,
    required this.primaryColor,
    this.secondaryColor,
    required this.pattern,
    this.material,
    this.style,
    this.formality,
    required this.seasonsJson,
    required this.occasionsJson,
    this.size,
    this.brand,
    this.purchasePrice,
    required this.currency,
    this.purchaseDate,
    required this.isFavorite,
    required this.status,
    required this.wearCount,
    this.lastWornAt,
    this.notes,
    this.archivedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || subcategory != null) {
      map['subcategory'] = Variable<String>(subcategory);
    }
    map['primary_color'] = Variable<String>(primaryColor);
    if (!nullToAbsent || secondaryColor != null) {
      map['secondary_color'] = Variable<String>(secondaryColor);
    }
    map['pattern'] = Variable<String>(pattern);
    if (!nullToAbsent || material != null) {
      map['material'] = Variable<String>(material);
    }
    if (!nullToAbsent || style != null) {
      map['style'] = Variable<String>(style);
    }
    if (!nullToAbsent || formality != null) {
      map['formality'] = Variable<int>(formality);
    }
    map['seasons_json'] = Variable<String>(seasonsJson);
    map['occasions_json'] = Variable<String>(occasionsJson);
    if (!nullToAbsent || size != null) {
      map['size'] = Variable<String>(size);
    }
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    if (!nullToAbsent || purchasePrice != null) {
      map['purchase_price'] = Variable<String>(purchasePrice);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['status'] = Variable<String>(status);
    map['wear_count'] = Variable<int>(wearCount);
    if (!nullToAbsent || lastWornAt != null) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<DateTime>(archivedAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WardrobeItemsCompanion toCompanion(bool nullToAbsent) {
    return WardrobeItemsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      category: Value(category),
      subcategory: subcategory == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategory),
      primaryColor: Value(primaryColor),
      secondaryColor: secondaryColor == null && nullToAbsent
          ? const Value.absent()
          : Value(secondaryColor),
      pattern: Value(pattern),
      material: material == null && nullToAbsent
          ? const Value.absent()
          : Value(material),
      style: style == null && nullToAbsent
          ? const Value.absent()
          : Value(style),
      formality: formality == null && nullToAbsent
          ? const Value.absent()
          : Value(formality),
      seasonsJson: Value(seasonsJson),
      occasionsJson: Value(occasionsJson),
      size: size == null && nullToAbsent ? const Value.absent() : Value(size),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      purchasePrice: purchasePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(purchasePrice),
      currency: Value(currency),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      isFavorite: Value(isFavorite),
      status: Value(status),
      wearCount: Value(wearCount),
      lastWornAt: lastWornAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastWornAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WardrobeItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WardrobeItem(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<String>(json['category']),
      subcategory: serializer.fromJson<String?>(json['subcategory']),
      primaryColor: serializer.fromJson<String>(json['primaryColor']),
      secondaryColor: serializer.fromJson<String?>(json['secondaryColor']),
      pattern: serializer.fromJson<String>(json['pattern']),
      material: serializer.fromJson<String?>(json['material']),
      style: serializer.fromJson<String?>(json['style']),
      formality: serializer.fromJson<int?>(json['formality']),
      seasonsJson: serializer.fromJson<String>(json['seasonsJson']),
      occasionsJson: serializer.fromJson<String>(json['occasionsJson']),
      size: serializer.fromJson<String?>(json['size']),
      brand: serializer.fromJson<String?>(json['brand']),
      purchasePrice: serializer.fromJson<String?>(json['purchasePrice']),
      currency: serializer.fromJson<String>(json['currency']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      status: serializer.fromJson<String>(json['status']),
      wearCount: serializer.fromJson<int>(json['wearCount']),
      lastWornAt: serializer.fromJson<DateTime?>(json['lastWornAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(category),
      'subcategory': serializer.toJson<String?>(subcategory),
      'primaryColor': serializer.toJson<String>(primaryColor),
      'secondaryColor': serializer.toJson<String?>(secondaryColor),
      'pattern': serializer.toJson<String>(pattern),
      'material': serializer.toJson<String?>(material),
      'style': serializer.toJson<String?>(style),
      'formality': serializer.toJson<int?>(formality),
      'seasonsJson': serializer.toJson<String>(seasonsJson),
      'occasionsJson': serializer.toJson<String>(occasionsJson),
      'size': serializer.toJson<String?>(size),
      'brand': serializer.toJson<String?>(brand),
      'purchasePrice': serializer.toJson<String?>(purchasePrice),
      'currency': serializer.toJson<String>(currency),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'status': serializer.toJson<String>(status),
      'wearCount': serializer.toJson<int>(wearCount),
      'lastWornAt': serializer.toJson<DateTime?>(lastWornAt),
      'notes': serializer.toJson<String?>(notes),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WardrobeItem copyWith({
    String? id,
    String? userId,
    String? name,
    String? category,
    Value<String?> subcategory = const Value.absent(),
    String? primaryColor,
    Value<String?> secondaryColor = const Value.absent(),
    String? pattern,
    Value<String?> material = const Value.absent(),
    Value<String?> style = const Value.absent(),
    Value<int?> formality = const Value.absent(),
    String? seasonsJson,
    String? occasionsJson,
    Value<String?> size = const Value.absent(),
    Value<String?> brand = const Value.absent(),
    Value<String?> purchasePrice = const Value.absent(),
    String? currency,
    Value<DateTime?> purchaseDate = const Value.absent(),
    bool? isFavorite,
    String? status,
    int? wearCount,
    Value<DateTime?> lastWornAt = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<DateTime?> archivedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WardrobeItem(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    category: category ?? this.category,
    subcategory: subcategory.present ? subcategory.value : this.subcategory,
    primaryColor: primaryColor ?? this.primaryColor,
    secondaryColor: secondaryColor.present
        ? secondaryColor.value
        : this.secondaryColor,
    pattern: pattern ?? this.pattern,
    material: material.present ? material.value : this.material,
    style: style.present ? style.value : this.style,
    formality: formality.present ? formality.value : this.formality,
    seasonsJson: seasonsJson ?? this.seasonsJson,
    occasionsJson: occasionsJson ?? this.occasionsJson,
    size: size.present ? size.value : this.size,
    brand: brand.present ? brand.value : this.brand,
    purchasePrice: purchasePrice.present
        ? purchasePrice.value
        : this.purchasePrice,
    currency: currency ?? this.currency,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    isFavorite: isFavorite ?? this.isFavorite,
    status: status ?? this.status,
    wearCount: wearCount ?? this.wearCount,
    lastWornAt: lastWornAt.present ? lastWornAt.value : this.lastWornAt,
    notes: notes.present ? notes.value : this.notes,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WardrobeItem copyWithCompanion(WardrobeItemsCompanion data) {
    return WardrobeItem(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      subcategory: data.subcategory.present
          ? data.subcategory.value
          : this.subcategory,
      primaryColor: data.primaryColor.present
          ? data.primaryColor.value
          : this.primaryColor,
      secondaryColor: data.secondaryColor.present
          ? data.secondaryColor.value
          : this.secondaryColor,
      pattern: data.pattern.present ? data.pattern.value : this.pattern,
      material: data.material.present ? data.material.value : this.material,
      style: data.style.present ? data.style.value : this.style,
      formality: data.formality.present ? data.formality.value : this.formality,
      seasonsJson: data.seasonsJson.present
          ? data.seasonsJson.value
          : this.seasonsJson,
      occasionsJson: data.occasionsJson.present
          ? data.occasionsJson.value
          : this.occasionsJson,
      size: data.size.present ? data.size.value : this.size,
      brand: data.brand.present ? data.brand.value : this.brand,
      purchasePrice: data.purchasePrice.present
          ? data.purchasePrice.value
          : this.purchasePrice,
      currency: data.currency.present ? data.currency.value : this.currency,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      status: data.status.present ? data.status.value : this.status,
      wearCount: data.wearCount.present ? data.wearCount.value : this.wearCount,
      lastWornAt: data.lastWornAt.present
          ? data.lastWornAt.value
          : this.lastWornAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WardrobeItem(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('primaryColor: $primaryColor, ')
          ..write('secondaryColor: $secondaryColor, ')
          ..write('pattern: $pattern, ')
          ..write('material: $material, ')
          ..write('style: $style, ')
          ..write('formality: $formality, ')
          ..write('seasonsJson: $seasonsJson, ')
          ..write('occasionsJson: $occasionsJson, ')
          ..write('size: $size, ')
          ..write('brand: $brand, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('currency: $currency, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('status: $status, ')
          ..write('wearCount: $wearCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('notes: $notes, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    userId,
    name,
    category,
    subcategory,
    primaryColor,
    secondaryColor,
    pattern,
    material,
    style,
    formality,
    seasonsJson,
    occasionsJson,
    size,
    brand,
    purchasePrice,
    currency,
    purchaseDate,
    isFavorite,
    status,
    wearCount,
    lastWornAt,
    notes,
    archivedAt,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WardrobeItem &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.category == this.category &&
          other.subcategory == this.subcategory &&
          other.primaryColor == this.primaryColor &&
          other.secondaryColor == this.secondaryColor &&
          other.pattern == this.pattern &&
          other.material == this.material &&
          other.style == this.style &&
          other.formality == this.formality &&
          other.seasonsJson == this.seasonsJson &&
          other.occasionsJson == this.occasionsJson &&
          other.size == this.size &&
          other.brand == this.brand &&
          other.purchasePrice == this.purchasePrice &&
          other.currency == this.currency &&
          other.purchaseDate == this.purchaseDate &&
          other.isFavorite == this.isFavorite &&
          other.status == this.status &&
          other.wearCount == this.wearCount &&
          other.lastWornAt == this.lastWornAt &&
          other.notes == this.notes &&
          other.archivedAt == this.archivedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WardrobeItemsCompanion extends UpdateCompanion<WardrobeItem> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> category;
  final Value<String?> subcategory;
  final Value<String> primaryColor;
  final Value<String?> secondaryColor;
  final Value<String> pattern;
  final Value<String?> material;
  final Value<String?> style;
  final Value<int?> formality;
  final Value<String> seasonsJson;
  final Value<String> occasionsJson;
  final Value<String?> size;
  final Value<String?> brand;
  final Value<String?> purchasePrice;
  final Value<String> currency;
  final Value<DateTime?> purchaseDate;
  final Value<bool> isFavorite;
  final Value<String> status;
  final Value<int> wearCount;
  final Value<DateTime?> lastWornAt;
  final Value<String?> notes;
  final Value<DateTime?> archivedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WardrobeItemsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.primaryColor = const Value.absent(),
    this.secondaryColor = const Value.absent(),
    this.pattern = const Value.absent(),
    this.material = const Value.absent(),
    this.style = const Value.absent(),
    this.formality = const Value.absent(),
    this.seasonsJson = const Value.absent(),
    this.occasionsJson = const Value.absent(),
    this.size = const Value.absent(),
    this.brand = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    this.currency = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.status = const Value.absent(),
    this.wearCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WardrobeItemsCompanion.insert({
    required String id,
    required String userId,
    required String name,
    required String category,
    this.subcategory = const Value.absent(),
    required String primaryColor,
    this.secondaryColor = const Value.absent(),
    required String pattern,
    this.material = const Value.absent(),
    this.style = const Value.absent(),
    this.formality = const Value.absent(),
    required String seasonsJson,
    required String occasionsJson,
    this.size = const Value.absent(),
    this.brand = const Value.absent(),
    this.purchasePrice = const Value.absent(),
    required String currency,
    this.purchaseDate = const Value.absent(),
    this.isFavorite = const Value.absent(),
    required String status,
    this.wearCount = const Value.absent(),
    this.lastWornAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.archivedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       category = Value(category),
       primaryColor = Value(primaryColor),
       pattern = Value(pattern),
       seasonsJson = Value(seasonsJson),
       occasionsJson = Value(occasionsJson),
       currency = Value(currency),
       status = Value(status),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WardrobeItem> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? subcategory,
    Expression<String>? primaryColor,
    Expression<String>? secondaryColor,
    Expression<String>? pattern,
    Expression<String>? material,
    Expression<String>? style,
    Expression<int>? formality,
    Expression<String>? seasonsJson,
    Expression<String>? occasionsJson,
    Expression<String>? size,
    Expression<String>? brand,
    Expression<String>? purchasePrice,
    Expression<String>? currency,
    Expression<DateTime>? purchaseDate,
    Expression<bool>? isFavorite,
    Expression<String>? status,
    Expression<int>? wearCount,
    Expression<DateTime>? lastWornAt,
    Expression<String>? notes,
    Expression<DateTime>? archivedAt,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (primaryColor != null) 'primary_color': primaryColor,
      if (secondaryColor != null) 'secondary_color': secondaryColor,
      if (pattern != null) 'pattern': pattern,
      if (material != null) 'material': material,
      if (style != null) 'style': style,
      if (formality != null) 'formality': formality,
      if (seasonsJson != null) 'seasons_json': seasonsJson,
      if (occasionsJson != null) 'occasions_json': occasionsJson,
      if (size != null) 'size': size,
      if (brand != null) 'brand': brand,
      if (purchasePrice != null) 'purchase_price': purchasePrice,
      if (currency != null) 'currency': currency,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (status != null) 'status': status,
      if (wearCount != null) 'wear_count': wearCount,
      if (lastWornAt != null) 'last_worn_at': lastWornAt,
      if (notes != null) 'notes': notes,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WardrobeItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String>? category,
    Value<String?>? subcategory,
    Value<String>? primaryColor,
    Value<String?>? secondaryColor,
    Value<String>? pattern,
    Value<String?>? material,
    Value<String?>? style,
    Value<int?>? formality,
    Value<String>? seasonsJson,
    Value<String>? occasionsJson,
    Value<String?>? size,
    Value<String?>? brand,
    Value<String?>? purchasePrice,
    Value<String>? currency,
    Value<DateTime?>? purchaseDate,
    Value<bool>? isFavorite,
    Value<String>? status,
    Value<int>? wearCount,
    Value<DateTime?>? lastWornAt,
    Value<String?>? notes,
    Value<DateTime?>? archivedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WardrobeItemsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      pattern: pattern ?? this.pattern,
      material: material ?? this.material,
      style: style ?? this.style,
      formality: formality ?? this.formality,
      seasonsJson: seasonsJson ?? this.seasonsJson,
      occasionsJson: occasionsJson ?? this.occasionsJson,
      size: size ?? this.size,
      brand: brand ?? this.brand,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      currency: currency ?? this.currency,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      isFavorite: isFavorite ?? this.isFavorite,
      status: status ?? this.status,
      wearCount: wearCount ?? this.wearCount,
      lastWornAt: lastWornAt ?? this.lastWornAt,
      notes: notes ?? this.notes,
      archivedAt: archivedAt ?? this.archivedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subcategory.present) {
      map['subcategory'] = Variable<String>(subcategory.value);
    }
    if (primaryColor.present) {
      map['primary_color'] = Variable<String>(primaryColor.value);
    }
    if (secondaryColor.present) {
      map['secondary_color'] = Variable<String>(secondaryColor.value);
    }
    if (pattern.present) {
      map['pattern'] = Variable<String>(pattern.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(style.value);
    }
    if (formality.present) {
      map['formality'] = Variable<int>(formality.value);
    }
    if (seasonsJson.present) {
      map['seasons_json'] = Variable<String>(seasonsJson.value);
    }
    if (occasionsJson.present) {
      map['occasions_json'] = Variable<String>(occasionsJson.value);
    }
    if (size.present) {
      map['size'] = Variable<String>(size.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (purchasePrice.present) {
      map['purchase_price'] = Variable<String>(purchasePrice.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (wearCount.present) {
      map['wear_count'] = Variable<int>(wearCount.value);
    }
    if (lastWornAt.present) {
      map['last_worn_at'] = Variable<DateTime>(lastWornAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<DateTime>(archivedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WardrobeItemsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('primaryColor: $primaryColor, ')
          ..write('secondaryColor: $secondaryColor, ')
          ..write('pattern: $pattern, ')
          ..write('material: $material, ')
          ..write('style: $style, ')
          ..write('formality: $formality, ')
          ..write('seasonsJson: $seasonsJson, ')
          ..write('occasionsJson: $occasionsJson, ')
          ..write('size: $size, ')
          ..write('brand: $brand, ')
          ..write('purchasePrice: $purchasePrice, ')
          ..write('currency: $currency, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('status: $status, ')
          ..write('wearCount: $wearCount, ')
          ..write('lastWornAt: $lastWornAt, ')
          ..write('notes: $notes, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WardrobeItemImagesTable extends WardrobeItemImages
    with TableInfo<$WardrobeItemImagesTable, WardrobeItemImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WardrobeItemImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wardrobeItemIdMeta = const VerificationMeta(
    'wardrobeItemId',
  );
  @override
  late final GeneratedColumn<String> wardrobeItemId = GeneratedColumn<String>(
    'wardrobe_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wardrobe_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _objectKeyMeta = const VerificationMeta(
    'objectKey',
  );
  @override
  late final GeneratedColumn<String> objectKey = GeneratedColumn<String>(
    'object_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _byteSizeMeta = const VerificationMeta(
    'byteSize',
  );
  @override
  late final GeneratedColumn<int> byteSize = GeneratedColumn<int>(
    'byte_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checksumSha256Meta = const VerificationMeta(
    'checksumSha256',
  );
  @override
  late final GeneratedColumn<String> checksumSha256 = GeneratedColumn<String>(
    'checksum_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wardrobeItemId,
    objectKey,
    mimeType,
    byteSize,
    width,
    height,
    checksumSha256,
    isPrimary,
    sortOrder,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wardrobe_item_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<WardrobeItemImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('wardrobe_item_id')) {
      context.handle(
        _wardrobeItemIdMeta,
        wardrobeItemId.isAcceptableOrUnknown(
          data['wardrobe_item_id']!,
          _wardrobeItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wardrobeItemIdMeta);
    }
    if (data.containsKey('object_key')) {
      context.handle(
        _objectKeyMeta,
        objectKey.isAcceptableOrUnknown(data['object_key']!, _objectKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_objectKeyMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('byte_size')) {
      context.handle(
        _byteSizeMeta,
        byteSize.isAcceptableOrUnknown(data['byte_size']!, _byteSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_byteSizeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('checksum_sha256')) {
      context.handle(
        _checksumSha256Meta,
        checksumSha256.isAcceptableOrUnknown(
          data['checksum_sha256']!,
          _checksumSha256Meta,
        ),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WardrobeItemImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WardrobeItemImage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wardrobeItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wardrobe_item_id'],
      )!,
      objectKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}object_key'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      byteSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}byte_size'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      checksumSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum_sha256'],
      ),
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WardrobeItemImagesTable createAlias(String alias) {
    return $WardrobeItemImagesTable(attachedDatabase, alias);
  }
}

class WardrobeItemImage extends DataClass
    implements Insertable<WardrobeItemImage> {
  final String id;
  final String wardrobeItemId;
  final String objectKey;
  final String mimeType;
  final int byteSize;
  final int width;
  final int height;
  final String? checksumSha256;
  final bool isPrimary;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WardrobeItemImage({
    required this.id,
    required this.wardrobeItemId,
    required this.objectKey,
    required this.mimeType,
    required this.byteSize,
    required this.width,
    required this.height,
    this.checksumSha256,
    required this.isPrimary,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['wardrobe_item_id'] = Variable<String>(wardrobeItemId);
    map['object_key'] = Variable<String>(objectKey);
    map['mime_type'] = Variable<String>(mimeType);
    map['byte_size'] = Variable<int>(byteSize);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    if (!nullToAbsent || checksumSha256 != null) {
      map['checksum_sha256'] = Variable<String>(checksumSha256);
    }
    map['is_primary'] = Variable<bool>(isPrimary);
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WardrobeItemImagesCompanion toCompanion(bool nullToAbsent) {
    return WardrobeItemImagesCompanion(
      id: Value(id),
      wardrobeItemId: Value(wardrobeItemId),
      objectKey: Value(objectKey),
      mimeType: Value(mimeType),
      byteSize: Value(byteSize),
      width: Value(width),
      height: Value(height),
      checksumSha256: checksumSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(checksumSha256),
      isPrimary: Value(isPrimary),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WardrobeItemImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WardrobeItemImage(
      id: serializer.fromJson<String>(json['id']),
      wardrobeItemId: serializer.fromJson<String>(json['wardrobeItemId']),
      objectKey: serializer.fromJson<String>(json['objectKey']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      byteSize: serializer.fromJson<int>(json['byteSize']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      checksumSha256: serializer.fromJson<String?>(json['checksumSha256']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wardrobeItemId': serializer.toJson<String>(wardrobeItemId),
      'objectKey': serializer.toJson<String>(objectKey),
      'mimeType': serializer.toJson<String>(mimeType),
      'byteSize': serializer.toJson<int>(byteSize),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'checksumSha256': serializer.toJson<String?>(checksumSha256),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WardrobeItemImage copyWith({
    String? id,
    String? wardrobeItemId,
    String? objectKey,
    String? mimeType,
    int? byteSize,
    int? width,
    int? height,
    Value<String?> checksumSha256 = const Value.absent(),
    bool? isPrimary,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WardrobeItemImage(
    id: id ?? this.id,
    wardrobeItemId: wardrobeItemId ?? this.wardrobeItemId,
    objectKey: objectKey ?? this.objectKey,
    mimeType: mimeType ?? this.mimeType,
    byteSize: byteSize ?? this.byteSize,
    width: width ?? this.width,
    height: height ?? this.height,
    checksumSha256: checksumSha256.present
        ? checksumSha256.value
        : this.checksumSha256,
    isPrimary: isPrimary ?? this.isPrimary,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WardrobeItemImage copyWithCompanion(WardrobeItemImagesCompanion data) {
    return WardrobeItemImage(
      id: data.id.present ? data.id.value : this.id,
      wardrobeItemId: data.wardrobeItemId.present
          ? data.wardrobeItemId.value
          : this.wardrobeItemId,
      objectKey: data.objectKey.present ? data.objectKey.value : this.objectKey,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      byteSize: data.byteSize.present ? data.byteSize.value : this.byteSize,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      checksumSha256: data.checksumSha256.present
          ? data.checksumSha256.value
          : this.checksumSha256,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WardrobeItemImage(')
          ..write('id: $id, ')
          ..write('wardrobeItemId: $wardrobeItemId, ')
          ..write('objectKey: $objectKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    wardrobeItemId,
    objectKey,
    mimeType,
    byteSize,
    width,
    height,
    checksumSha256,
    isPrimary,
    sortOrder,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WardrobeItemImage &&
          other.id == this.id &&
          other.wardrobeItemId == this.wardrobeItemId &&
          other.objectKey == this.objectKey &&
          other.mimeType == this.mimeType &&
          other.byteSize == this.byteSize &&
          other.width == this.width &&
          other.height == this.height &&
          other.checksumSha256 == this.checksumSha256 &&
          other.isPrimary == this.isPrimary &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WardrobeItemImagesCompanion extends UpdateCompanion<WardrobeItemImage> {
  final Value<String> id;
  final Value<String> wardrobeItemId;
  final Value<String> objectKey;
  final Value<String> mimeType;
  final Value<int> byteSize;
  final Value<int> width;
  final Value<int> height;
  final Value<String?> checksumSha256;
  final Value<bool> isPrimary;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WardrobeItemImagesCompanion({
    this.id = const Value.absent(),
    this.wardrobeItemId = const Value.absent(),
    this.objectKey = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.byteSize = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WardrobeItemImagesCompanion.insert({
    required String id,
    required String wardrobeItemId,
    required String objectKey,
    required String mimeType,
    required int byteSize,
    required int width,
    required int height,
    this.checksumSha256 = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wardrobeItemId = Value(wardrobeItemId),
       objectKey = Value(objectKey),
       mimeType = Value(mimeType),
       byteSize = Value(byteSize),
       width = Value(width),
       height = Value(height),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WardrobeItemImage> custom({
    Expression<String>? id,
    Expression<String>? wardrobeItemId,
    Expression<String>? objectKey,
    Expression<String>? mimeType,
    Expression<int>? byteSize,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? checksumSha256,
    Expression<bool>? isPrimary,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wardrobeItemId != null) 'wardrobe_item_id': wardrobeItemId,
      if (objectKey != null) 'object_key': objectKey,
      if (mimeType != null) 'mime_type': mimeType,
      if (byteSize != null) 'byte_size': byteSize,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (checksumSha256 != null) 'checksum_sha256': checksumSha256,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WardrobeItemImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? wardrobeItemId,
    Value<String>? objectKey,
    Value<String>? mimeType,
    Value<int>? byteSize,
    Value<int>? width,
    Value<int>? height,
    Value<String?>? checksumSha256,
    Value<bool>? isPrimary,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WardrobeItemImagesCompanion(
      id: id ?? this.id,
      wardrobeItemId: wardrobeItemId ?? this.wardrobeItemId,
      objectKey: objectKey ?? this.objectKey,
      mimeType: mimeType ?? this.mimeType,
      byteSize: byteSize ?? this.byteSize,
      width: width ?? this.width,
      height: height ?? this.height,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      isPrimary: isPrimary ?? this.isPrimary,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wardrobeItemId.present) {
      map['wardrobe_item_id'] = Variable<String>(wardrobeItemId.value);
    }
    if (objectKey.present) {
      map['object_key'] = Variable<String>(objectKey.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (byteSize.present) {
      map['byte_size'] = Variable<int>(byteSize.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (checksumSha256.present) {
      map['checksum_sha256'] = Variable<String>(checksumSha256.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WardrobeItemImagesCompanion(')
          ..write('id: $id, ')
          ..write('wardrobeItemId: $wardrobeItemId, ')
          ..write('objectKey: $objectKey, ')
          ..write('mimeType: $mimeType, ')
          ..write('byteSize: $byteSize, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WearHistoriesTable extends WearHistories
    with TableInfo<$WearHistoriesTable, WearHistory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WearHistoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wardrobeItemIdMeta = const VerificationMeta(
    'wardrobeItemId',
  );
  @override
  late final GeneratedColumn<String> wardrobeItemId = GeneratedColumn<String>(
    'wardrobe_item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES wardrobe_items (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wornAtMeta = const VerificationMeta('wornAt');
  @override
  late final GeneratedColumn<DateTime> wornAt = GeneratedColumn<DateTime>(
    'worn_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occasionMeta = const VerificationMeta(
    'occasion',
  );
  @override
  late final GeneratedColumn<String> occasion = GeneratedColumn<String>(
    'occasion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wardrobeItemId,
    wornAt,
    occasion,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wear_histories';
  @override
  VerificationContext validateIntegrity(
    Insertable<WearHistory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('wardrobe_item_id')) {
      context.handle(
        _wardrobeItemIdMeta,
        wardrobeItemId.isAcceptableOrUnknown(
          data['wardrobe_item_id']!,
          _wardrobeItemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wardrobeItemIdMeta);
    }
    if (data.containsKey('worn_at')) {
      context.handle(
        _wornAtMeta,
        wornAt.isAcceptableOrUnknown(data['worn_at']!, _wornAtMeta),
      );
    } else if (isInserting) {
      context.missing(_wornAtMeta);
    }
    if (data.containsKey('occasion')) {
      context.handle(
        _occasionMeta,
        occasion.isAcceptableOrUnknown(data['occasion']!, _occasionMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WearHistory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WearHistory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wardrobeItemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wardrobe_item_id'],
      )!,
      wornAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}worn_at'],
      )!,
      occasion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasion'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WearHistoriesTable createAlias(String alias) {
    return $WearHistoriesTable(attachedDatabase, alias);
  }
}

class WearHistory extends DataClass implements Insertable<WearHistory> {
  final String id;
  final String wardrobeItemId;
  final DateTime wornAt;
  final String? occasion;
  final String? notes;
  final DateTime createdAt;
  const WearHistory({
    required this.id,
    required this.wardrobeItemId,
    required this.wornAt,
    this.occasion,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['wardrobe_item_id'] = Variable<String>(wardrobeItemId);
    map['worn_at'] = Variable<DateTime>(wornAt);
    if (!nullToAbsent || occasion != null) {
      map['occasion'] = Variable<String>(occasion);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WearHistoriesCompanion toCompanion(bool nullToAbsent) {
    return WearHistoriesCompanion(
      id: Value(id),
      wardrobeItemId: Value(wardrobeItemId),
      wornAt: Value(wornAt),
      occasion: occasion == null && nullToAbsent
          ? const Value.absent()
          : Value(occasion),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory WearHistory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WearHistory(
      id: serializer.fromJson<String>(json['id']),
      wardrobeItemId: serializer.fromJson<String>(json['wardrobeItemId']),
      wornAt: serializer.fromJson<DateTime>(json['wornAt']),
      occasion: serializer.fromJson<String?>(json['occasion']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wardrobeItemId': serializer.toJson<String>(wardrobeItemId),
      'wornAt': serializer.toJson<DateTime>(wornAt),
      'occasion': serializer.toJson<String?>(occasion),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WearHistory copyWith({
    String? id,
    String? wardrobeItemId,
    DateTime? wornAt,
    Value<String?> occasion = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => WearHistory(
    id: id ?? this.id,
    wardrobeItemId: wardrobeItemId ?? this.wardrobeItemId,
    wornAt: wornAt ?? this.wornAt,
    occasion: occasion.present ? occasion.value : this.occasion,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  WearHistory copyWithCompanion(WearHistoriesCompanion data) {
    return WearHistory(
      id: data.id.present ? data.id.value : this.id,
      wardrobeItemId: data.wardrobeItemId.present
          ? data.wardrobeItemId.value
          : this.wardrobeItemId,
      wornAt: data.wornAt.present ? data.wornAt.value : this.wornAt,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WearHistory(')
          ..write('id: $id, ')
          ..write('wardrobeItemId: $wardrobeItemId, ')
          ..write('wornAt: $wornAt, ')
          ..write('occasion: $occasion, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, wardrobeItemId, wornAt, occasion, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WearHistory &&
          other.id == this.id &&
          other.wardrobeItemId == this.wardrobeItemId &&
          other.wornAt == this.wornAt &&
          other.occasion == this.occasion &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class WearHistoriesCompanion extends UpdateCompanion<WearHistory> {
  final Value<String> id;
  final Value<String> wardrobeItemId;
  final Value<DateTime> wornAt;
  final Value<String?> occasion;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WearHistoriesCompanion({
    this.id = const Value.absent(),
    this.wardrobeItemId = const Value.absent(),
    this.wornAt = const Value.absent(),
    this.occasion = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WearHistoriesCompanion.insert({
    required String id,
    required String wardrobeItemId,
    required DateTime wornAt,
    this.occasion = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       wardrobeItemId = Value(wardrobeItemId),
       wornAt = Value(wornAt),
       createdAt = Value(createdAt);
  static Insertable<WearHistory> custom({
    Expression<String>? id,
    Expression<String>? wardrobeItemId,
    Expression<DateTime>? wornAt,
    Expression<String>? occasion,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wardrobeItemId != null) 'wardrobe_item_id': wardrobeItemId,
      if (wornAt != null) 'worn_at': wornAt,
      if (occasion != null) 'occasion': occasion,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WearHistoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? wardrobeItemId,
    Value<DateTime>? wornAt,
    Value<String?>? occasion,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WearHistoriesCompanion(
      id: id ?? this.id,
      wardrobeItemId: wardrobeItemId ?? this.wardrobeItemId,
      wornAt: wornAt ?? this.wornAt,
      occasion: occasion ?? this.occasion,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wardrobeItemId.present) {
      map['wardrobe_item_id'] = Variable<String>(wardrobeItemId.value);
    }
    if (wornAt.present) {
      map['worn_at'] = Variable<DateTime>(wornAt.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(occasion.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WearHistoriesCompanion(')
          ..write('id: $id, ')
          ..write('wardrobeItemId: $wardrobeItemId, ')
          ..write('wornAt: $wornAt, ')
          ..write('occasion: $occasion, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WardrobeItemsTable wardrobeItems = $WardrobeItemsTable(this);
  late final $WardrobeItemImagesTable wardrobeItemImages =
      $WardrobeItemImagesTable(this);
  late final $WearHistoriesTable wearHistories = $WearHistoriesTable(this);
  late final Index wardrobeItemsUserStatus = Index(
    'wardrobe_items_user_status',
    'CREATE INDEX wardrobe_items_user_status ON wardrobe_items (user_id, status)',
  );
  late final Index wardrobeItemsUserCategory = Index(
    'wardrobe_items_user_category',
    'CREATE INDEX wardrobe_items_user_category ON wardrobe_items (user_id, category)',
  );
  late final Index wardrobeItemsUserFavorite = Index(
    'wardrobe_items_user_favorite',
    'CREATE INDEX wardrobe_items_user_favorite ON wardrobe_items (user_id, is_favorite)',
  );
  late final Index wardrobeItemsUserCreated = Index(
    'wardrobe_items_user_created',
    'CREATE INDEX wardrobe_items_user_created ON wardrobe_items (user_id, created_at)',
  );
  late final Index wardrobeItemsUserLastWorn = Index(
    'wardrobe_items_user_last_worn',
    'CREATE INDEX wardrobe_items_user_last_worn ON wardrobe_items (user_id, last_worn_at)',
  );
  late final Index wardrobeItemImagesItemPrimarySort = Index(
    'wardrobe_item_images_item_primary_sort',
    'CREATE INDEX wardrobe_item_images_item_primary_sort ON wardrobe_item_images (wardrobe_item_id, is_primary, sort_order)',
  );
  late final Index wearHistoryItemWorn = Index(
    'wear_history_item_worn',
    'CREATE INDEX wear_history_item_worn ON wear_histories (wardrobe_item_id, worn_at)',
  );
  late final Index wearHistoryWorn = Index(
    'wear_history_worn',
    'CREATE INDEX wear_history_worn ON wear_histories (worn_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    wardrobeItems,
    wardrobeItemImages,
    wearHistories,
    wardrobeItemsUserStatus,
    wardrobeItemsUserCategory,
    wardrobeItemsUserFavorite,
    wardrobeItemsUserCreated,
    wardrobeItemsUserLastWorn,
    wardrobeItemImagesItemPrimarySort,
    wearHistoryItemWorn,
    wearHistoryWorn,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wardrobe_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wardrobe_item_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'wardrobe_items',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('wear_histories', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$WardrobeItemsTableCreateCompanionBuilder =
    WardrobeItemsCompanion Function({
      required String id,
      required String userId,
      required String name,
      required String category,
      Value<String?> subcategory,
      required String primaryColor,
      Value<String?> secondaryColor,
      required String pattern,
      Value<String?> material,
      Value<String?> style,
      Value<int?> formality,
      required String seasonsJson,
      required String occasionsJson,
      Value<String?> size,
      Value<String?> brand,
      Value<String?> purchasePrice,
      required String currency,
      Value<DateTime?> purchaseDate,
      Value<bool> isFavorite,
      required String status,
      Value<int> wearCount,
      Value<DateTime?> lastWornAt,
      Value<String?> notes,
      Value<DateTime?> archivedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WardrobeItemsTableUpdateCompanionBuilder =
    WardrobeItemsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> name,
      Value<String> category,
      Value<String?> subcategory,
      Value<String> primaryColor,
      Value<String?> secondaryColor,
      Value<String> pattern,
      Value<String?> material,
      Value<String?> style,
      Value<int?> formality,
      Value<String> seasonsJson,
      Value<String> occasionsJson,
      Value<String?> size,
      Value<String?> brand,
      Value<String?> purchasePrice,
      Value<String> currency,
      Value<DateTime?> purchaseDate,
      Value<bool> isFavorite,
      Value<String> status,
      Value<int> wearCount,
      Value<DateTime?> lastWornAt,
      Value<String?> notes,
      Value<DateTime?> archivedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$WardrobeItemsTableReferences
    extends BaseReferences<_$AppDatabase, $WardrobeItemsTable, WardrobeItem> {
  $$WardrobeItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$WardrobeItemImagesTable, List<WardrobeItemImage>>
  _wardrobeItemImagesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.wardrobeItemImages,
        aliasName: 'wardrobe_items__id__wardrobe_item_images__wardrobe_item_id',
      );

  $$WardrobeItemImagesTableProcessedTableManager get wardrobeItemImagesRefs {
    final manager = $$WardrobeItemImagesTableTableManager(
      $_db,
      $_db.wardrobeItemImages,
    ).filter((f) => f.wardrobeItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _wardrobeItemImagesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WearHistoriesTable, List<WearHistory>>
  _wearHistoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.wearHistories,
    aliasName: 'wardrobe_items__id__wear_histories__wardrobe_item_id',
  );

  $$WearHistoriesTableProcessedTableManager get wearHistoriesRefs {
    final manager = $$WearHistoriesTableTableManager(
      $_db,
      $_db.wearHistories,
    ).filter((f) => f.wardrobeItemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_wearHistoriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WardrobeItemsTableFilterComposer
    extends Composer<_$AppDatabase, $WardrobeItemsTable> {
  $$WardrobeItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryColor => $composableBuilder(
    column: $table.primaryColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryColor => $composableBuilder(
    column: $table.secondaryColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formality => $composableBuilder(
    column: $table.formality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seasonsJson => $composableBuilder(
    column: $table.seasonsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occasionsJson => $composableBuilder(
    column: $table.occasionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wearCount => $composableBuilder(
    column: $table.wearCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> wardrobeItemImagesRefs(
    Expression<bool> Function($$WardrobeItemImagesTableFilterComposer f) f,
  ) {
    final $$WardrobeItemImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wardrobeItemImages,
      getReferencedColumn: (t) => t.wardrobeItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemImagesTableFilterComposer(
            $db: $db,
            $table: $db.wardrobeItemImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> wearHistoriesRefs(
    Expression<bool> Function($$WearHistoriesTableFilterComposer f) f,
  ) {
    final $$WearHistoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wearHistories,
      getReferencedColumn: (t) => t.wardrobeItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WearHistoriesTableFilterComposer(
            $db: $db,
            $table: $db.wearHistories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WardrobeItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $WardrobeItemsTable> {
  $$WardrobeItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryColor => $composableBuilder(
    column: $table.primaryColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryColor => $composableBuilder(
    column: $table.secondaryColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pattern => $composableBuilder(
    column: $table.pattern,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formality => $composableBuilder(
    column: $table.formality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasonsJson => $composableBuilder(
    column: $table.seasonsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occasionsJson => $composableBuilder(
    column: $table.occasionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wearCount => $composableBuilder(
    column: $table.wearCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WardrobeItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WardrobeItemsTable> {
  $$WardrobeItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryColor => $composableBuilder(
    column: $table.primaryColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryColor => $composableBuilder(
    column: $table.secondaryColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pattern =>
      $composableBuilder(column: $table.pattern, builder: (column) => column);

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);

  GeneratedColumn<String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<int> get formality =>
      $composableBuilder(column: $table.formality, builder: (column) => column);

  GeneratedColumn<String> get seasonsJson => $composableBuilder(
    column: $table.seasonsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get occasionsJson => $composableBuilder(
    column: $table.occasionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get purchasePrice => $composableBuilder(
    column: $table.purchasePrice,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get wearCount =>
      $composableBuilder(column: $table.wearCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastWornAt => $composableBuilder(
    column: $table.lastWornAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> wardrobeItemImagesRefs<T extends Object>(
    Expression<T> Function($$WardrobeItemImagesTableAnnotationComposer a) f,
  ) {
    final $$WardrobeItemImagesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.wardrobeItemImages,
          getReferencedColumn: (t) => t.wardrobeItemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WardrobeItemImagesTableAnnotationComposer(
                $db: $db,
                $table: $db.wardrobeItemImages,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> wearHistoriesRefs<T extends Object>(
    Expression<T> Function($$WearHistoriesTableAnnotationComposer a) f,
  ) {
    final $$WearHistoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.wearHistories,
      getReferencedColumn: (t) => t.wardrobeItemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WearHistoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.wearHistories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WardrobeItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WardrobeItemsTable,
          WardrobeItem,
          $$WardrobeItemsTableFilterComposer,
          $$WardrobeItemsTableOrderingComposer,
          $$WardrobeItemsTableAnnotationComposer,
          $$WardrobeItemsTableCreateCompanionBuilder,
          $$WardrobeItemsTableUpdateCompanionBuilder,
          (WardrobeItem, $$WardrobeItemsTableReferences),
          WardrobeItem,
          PrefetchHooks Function({
            bool wardrobeItemImagesRefs,
            bool wearHistoriesRefs,
          })
        > {
  $$WardrobeItemsTableTableManager(_$AppDatabase db, $WardrobeItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WardrobeItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WardrobeItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WardrobeItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> subcategory = const Value.absent(),
                Value<String> primaryColor = const Value.absent(),
                Value<String?> secondaryColor = const Value.absent(),
                Value<String> pattern = const Value.absent(),
                Value<String?> material = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<int?> formality = const Value.absent(),
                Value<String> seasonsJson = const Value.absent(),
                Value<String> occasionsJson = const Value.absent(),
                Value<String?> size = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> purchasePrice = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> wearCount = const Value.absent(),
                Value<DateTime?> lastWornAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WardrobeItemsCompanion(
                id: id,
                userId: userId,
                name: name,
                category: category,
                subcategory: subcategory,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
                pattern: pattern,
                material: material,
                style: style,
                formality: formality,
                seasonsJson: seasonsJson,
                occasionsJson: occasionsJson,
                size: size,
                brand: brand,
                purchasePrice: purchasePrice,
                currency: currency,
                purchaseDate: purchaseDate,
                isFavorite: isFavorite,
                status: status,
                wearCount: wearCount,
                lastWornAt: lastWornAt,
                notes: notes,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String name,
                required String category,
                Value<String?> subcategory = const Value.absent(),
                required String primaryColor,
                Value<String?> secondaryColor = const Value.absent(),
                required String pattern,
                Value<String?> material = const Value.absent(),
                Value<String?> style = const Value.absent(),
                Value<int?> formality = const Value.absent(),
                required String seasonsJson,
                required String occasionsJson,
                Value<String?> size = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<String?> purchasePrice = const Value.absent(),
                required String currency,
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                required String status,
                Value<int> wearCount = const Value.absent(),
                Value<DateTime?> lastWornAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WardrobeItemsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                category: category,
                subcategory: subcategory,
                primaryColor: primaryColor,
                secondaryColor: secondaryColor,
                pattern: pattern,
                material: material,
                style: style,
                formality: formality,
                seasonsJson: seasonsJson,
                occasionsJson: occasionsJson,
                size: size,
                brand: brand,
                purchasePrice: purchasePrice,
                currency: currency,
                purchaseDate: purchaseDate,
                isFavorite: isFavorite,
                status: status,
                wearCount: wearCount,
                lastWornAt: lastWornAt,
                notes: notes,
                archivedAt: archivedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WardrobeItemsTable, WardrobeItem>(table),
                  $$WardrobeItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({wardrobeItemImagesRefs = false, wearHistoriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (wardrobeItemImagesRefs) db.wardrobeItemImages,
                    if (wearHistoriesRefs) db.wearHistories,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (wardrobeItemImagesRefs)
                        await $_getPrefetchedData<
                          WardrobeItem,
                          $WardrobeItemsTable,
                          WardrobeItemImage
                        >(
                          currentTable: table,
                          referencedTable: $$WardrobeItemsTableReferences
                              ._wardrobeItemImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WardrobeItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).wardrobeItemImagesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.wardrobeItemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (wearHistoriesRefs)
                        await $_getPrefetchedData<
                          WardrobeItem,
                          $WardrobeItemsTable,
                          WearHistory
                        >(
                          currentTable: table,
                          referencedTable: $$WardrobeItemsTableReferences
                              ._wearHistoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WardrobeItemsTableReferences(
                                db,
                                table,
                                p0,
                              ).wearHistoriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.wardrobeItemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WardrobeItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WardrobeItemsTable,
      WardrobeItem,
      $$WardrobeItemsTableFilterComposer,
      $$WardrobeItemsTableOrderingComposer,
      $$WardrobeItemsTableAnnotationComposer,
      $$WardrobeItemsTableCreateCompanionBuilder,
      $$WardrobeItemsTableUpdateCompanionBuilder,
      (WardrobeItem, $$WardrobeItemsTableReferences),
      WardrobeItem,
      PrefetchHooks Function({
        bool wardrobeItemImagesRefs,
        bool wearHistoriesRefs,
      })
    >;
typedef $$WardrobeItemImagesTableCreateCompanionBuilder =
    WardrobeItemImagesCompanion Function({
      required String id,
      required String wardrobeItemId,
      required String objectKey,
      required String mimeType,
      required int byteSize,
      required int width,
      required int height,
      Value<String?> checksumSha256,
      Value<bool> isPrimary,
      Value<int> sortOrder,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WardrobeItemImagesTableUpdateCompanionBuilder =
    WardrobeItemImagesCompanion Function({
      Value<String> id,
      Value<String> wardrobeItemId,
      Value<String> objectKey,
      Value<String> mimeType,
      Value<int> byteSize,
      Value<int> width,
      Value<int> height,
      Value<String?> checksumSha256,
      Value<bool> isPrimary,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$WardrobeItemImagesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WardrobeItemImagesTable,
          WardrobeItemImage
        > {
  $$WardrobeItemImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WardrobeItemsTable _wardrobeItemIdTable(_$AppDatabase db) =>
      db.wardrobeItems.createAlias(
        'wardrobe_item_images__wardrobe_item_id__wardrobe_items__id',
      );

  $$WardrobeItemsTableProcessedTableManager get wardrobeItemId {
    final $_column = $_itemColumn<String>('wardrobe_item_id')!;

    final manager = $$WardrobeItemsTableTableManager(
      $_db,
      $_db.wardrobeItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wardrobeItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WardrobeItemImagesTableFilterComposer
    extends Composer<_$AppDatabase, $WardrobeItemImagesTable> {
  $$WardrobeItemImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get objectKey => $composableBuilder(
    column: $table.objectKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WardrobeItemsTableFilterComposer get wardrobeItemId {
    final $$WardrobeItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableFilterComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WardrobeItemImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $WardrobeItemImagesTable> {
  $$WardrobeItemImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get objectKey => $composableBuilder(
    column: $table.objectKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get byteSize => $composableBuilder(
    column: $table.byteSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WardrobeItemsTableOrderingComposer get wardrobeItemId {
    final $$WardrobeItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableOrderingComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WardrobeItemImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WardrobeItemImagesTable> {
  $$WardrobeItemImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get objectKey =>
      $composableBuilder(column: $table.objectKey, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get byteSize =>
      $composableBuilder(column: $table.byteSize, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$WardrobeItemsTableAnnotationComposer get wardrobeItemId {
    final $$WardrobeItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WardrobeItemImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WardrobeItemImagesTable,
          WardrobeItemImage,
          $$WardrobeItemImagesTableFilterComposer,
          $$WardrobeItemImagesTableOrderingComposer,
          $$WardrobeItemImagesTableAnnotationComposer,
          $$WardrobeItemImagesTableCreateCompanionBuilder,
          $$WardrobeItemImagesTableUpdateCompanionBuilder,
          (WardrobeItemImage, $$WardrobeItemImagesTableReferences),
          WardrobeItemImage,
          PrefetchHooks Function({bool wardrobeItemId})
        > {
  $$WardrobeItemImagesTableTableManager(
    _$AppDatabase db,
    $WardrobeItemImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WardrobeItemImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WardrobeItemImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WardrobeItemImagesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wardrobeItemId = const Value.absent(),
                Value<String> objectKey = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> byteSize = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<String?> checksumSha256 = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WardrobeItemImagesCompanion(
                id: id,
                wardrobeItemId: wardrobeItemId,
                objectKey: objectKey,
                mimeType: mimeType,
                byteSize: byteSize,
                width: width,
                height: height,
                checksumSha256: checksumSha256,
                isPrimary: isPrimary,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wardrobeItemId,
                required String objectKey,
                required String mimeType,
                required int byteSize,
                required int width,
                required int height,
                Value<String?> checksumSha256 = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WardrobeItemImagesCompanion.insert(
                id: id,
                wardrobeItemId: wardrobeItemId,
                objectKey: objectKey,
                mimeType: mimeType,
                byteSize: byteSize,
                width: width,
                height: height,
                checksumSha256: checksumSha256,
                isPrimary: isPrimary,
                sortOrder: sortOrder,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WardrobeItemImagesTable, WardrobeItemImage>(
                    table,
                  ),
                  $$WardrobeItemImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wardrobeItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wardrobeItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wardrobeItemId,
                        referencedTable: $$WardrobeItemImagesTableReferences
                            ._wardrobeItemIdTable(db),
                        referencedColumn: $$WardrobeItemImagesTableReferences
                            ._wardrobeItemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WardrobeItemImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WardrobeItemImagesTable,
      WardrobeItemImage,
      $$WardrobeItemImagesTableFilterComposer,
      $$WardrobeItemImagesTableOrderingComposer,
      $$WardrobeItemImagesTableAnnotationComposer,
      $$WardrobeItemImagesTableCreateCompanionBuilder,
      $$WardrobeItemImagesTableUpdateCompanionBuilder,
      (WardrobeItemImage, $$WardrobeItemImagesTableReferences),
      WardrobeItemImage,
      PrefetchHooks Function({bool wardrobeItemId})
    >;
typedef $$WearHistoriesTableCreateCompanionBuilder =
    WearHistoriesCompanion Function({
      required String id,
      required String wardrobeItemId,
      required DateTime wornAt,
      Value<String?> occasion,
      Value<String?> notes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$WearHistoriesTableUpdateCompanionBuilder =
    WearHistoriesCompanion Function({
      Value<String> id,
      Value<String> wardrobeItemId,
      Value<DateTime> wornAt,
      Value<String?> occasion,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$WearHistoriesTableReferences
    extends BaseReferences<_$AppDatabase, $WearHistoriesTable, WearHistory> {
  $$WearHistoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WardrobeItemsTable _wardrobeItemIdTable(_$AppDatabase db) => db
      .wardrobeItems
      .createAlias('wear_histories__wardrobe_item_id__wardrobe_items__id');

  $$WardrobeItemsTableProcessedTableManager get wardrobeItemId {
    final $_column = $_itemColumn<String>('wardrobe_item_id')!;

    final manager = $$WardrobeItemsTableTableManager(
      $_db,
      $_db.wardrobeItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wardrobeItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WearHistoriesTableFilterComposer
    extends Composer<_$AppDatabase, $WearHistoriesTable> {
  $$WearHistoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get wornAt => $composableBuilder(
    column: $table.wornAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WardrobeItemsTableFilterComposer get wardrobeItemId {
    final $$WardrobeItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableFilterComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WearHistoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $WearHistoriesTable> {
  $$WearHistoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get wornAt => $composableBuilder(
    column: $table.wornAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WardrobeItemsTableOrderingComposer get wardrobeItemId {
    final $$WardrobeItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableOrderingComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WearHistoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WearHistoriesTable> {
  $$WearHistoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get wornAt =>
      $composableBuilder(column: $table.wornAt, builder: (column) => column);

  GeneratedColumn<String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$WardrobeItemsTableAnnotationComposer get wardrobeItemId {
    final $$WardrobeItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wardrobeItemId,
      referencedTable: $db.wardrobeItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WardrobeItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.wardrobeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WearHistoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WearHistoriesTable,
          WearHistory,
          $$WearHistoriesTableFilterComposer,
          $$WearHistoriesTableOrderingComposer,
          $$WearHistoriesTableAnnotationComposer,
          $$WearHistoriesTableCreateCompanionBuilder,
          $$WearHistoriesTableUpdateCompanionBuilder,
          (WearHistory, $$WearHistoriesTableReferences),
          WearHistory,
          PrefetchHooks Function({bool wardrobeItemId})
        > {
  $$WearHistoriesTableTableManager(_$AppDatabase db, $WearHistoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WearHistoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WearHistoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WearHistoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> wardrobeItemId = const Value.absent(),
                Value<DateTime> wornAt = const Value.absent(),
                Value<String?> occasion = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WearHistoriesCompanion(
                id: id,
                wardrobeItemId: wardrobeItemId,
                wornAt: wornAt,
                occasion: occasion,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String wardrobeItemId,
                required DateTime wornAt,
                Value<String?> occasion = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WearHistoriesCompanion.insert(
                id: id,
                wardrobeItemId: wardrobeItemId,
                wornAt: wornAt,
                occasion: occasion,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WearHistoriesTable, WearHistory>(table),
                  $$WearHistoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wardrobeItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wardrobeItemId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wardrobeItemId,
                        referencedTable: $$WearHistoriesTableReferences
                            ._wardrobeItemIdTable(db),
                        referencedColumn: $$WearHistoriesTableReferences
                            ._wardrobeItemIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WearHistoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WearHistoriesTable,
      WearHistory,
      $$WearHistoriesTableFilterComposer,
      $$WearHistoriesTableOrderingComposer,
      $$WearHistoriesTableAnnotationComposer,
      $$WearHistoriesTableCreateCompanionBuilder,
      $$WearHistoriesTableUpdateCompanionBuilder,
      (WearHistory, $$WearHistoriesTableReferences),
      WearHistory,
      PrefetchHooks Function({bool wardrobeItemId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WardrobeItemsTableTableManager get wardrobeItems =>
      $$WardrobeItemsTableTableManager(_db, _db.wardrobeItems);
  $$WardrobeItemImagesTableTableManager get wardrobeItemImages =>
      $$WardrobeItemImagesTableTableManager(_db, _db.wardrobeItemImages);
  $$WearHistoriesTableTableManager get wearHistories =>
      $$WearHistoriesTableTableManager(_db, _db.wearHistories);
}
