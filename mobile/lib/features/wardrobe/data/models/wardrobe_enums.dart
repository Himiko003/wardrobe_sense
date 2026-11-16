import 'package:json_annotation/json_annotation.dart';

enum WardrobeCategory {
  @JsonValue('TOPS')
  tops,

  @JsonValue('BOTTOMS')
  bottoms,

  @JsonValue('OUTERWEAR')
  outerwear,

  @JsonValue('FOOTWEAR')
  footwear,

  @JsonValue('ACCESSORIES')
  accessories,
}

enum WardrobeItemStatus {
  @JsonValue('ACTIVE')
  active,

  @JsonValue('UNAVAILABLE')
  unavailable,

  @JsonValue('ARCHIVED')
  archived,
}

enum WardrobePattern {
  @JsonValue('SOLID')
  solid,

  @JsonValue('STRIPED')
  striped,

  @JsonValue('CHECKED')
  checked,

  @JsonValue('PLAID')
  plaid,

  @JsonValue('GRAPHIC')
  graphic,

  @JsonValue('FLORAL')
  floral,

  @JsonValue('CAMOUFLAGE')
  camouflage,

  @JsonValue('ABSTRACT')
  abstract,

  @JsonValue('COLORBLOCK')
  colorblock,

  @JsonValue('OTHER')
  other,
}

enum WardrobeStyle {
  @JsonValue('CASUAL')
  casual,

  @JsonValue('SMART_CASUAL')
  smartCasual,

  @JsonValue('FORMAL')
  formal,

  @JsonValue('STREETWEAR')
  streetwear,

  @JsonValue('SPORTY')
  sporty,

  @JsonValue('MINIMAL')
  minimal,

  @JsonValue('VINTAGE')
  vintage,

  @JsonValue('WORKWEAR')
  workwear,

  @JsonValue('PREPPY')
  preppy,

  @JsonValue('OTHER')
  other,
}

enum WardrobeSeason {
  @JsonValue('ALL_SEASON')
  allSeason,

  @JsonValue('SPRING')
  spring,

  @JsonValue('SUMMER')
  summer,

  @JsonValue('AUTUMN')
  autumn,

  @JsonValue('WINTER')
  winter,
}

enum WardrobeOccasion {
  @JsonValue('CAMPUS')
  campus,

  @JsonValue('CASUAL')
  casual,

  @JsonValue('WORK')
  work,

  @JsonValue('DINNER')
  dinner,

  @JsonValue('FORMAL_EVENT')
  formalEvent,

  @JsonValue('PARTY')
  party,

  @JsonValue('SPORT')
  sport,

  @JsonValue('TRAVEL')
  travel,

  @JsonValue('OUTDOOR')
  outdoor,

  @JsonValue('DAILY')
  daily,

  @JsonValue('OTHER')
  other,
}