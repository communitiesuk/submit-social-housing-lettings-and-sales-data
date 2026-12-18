class BulkUpload::LettingsLogToCsv
  attr_reader :log, :line_ending, :col_offset, :overrides

  def initialize(log:, line_ending: "\n", col_offset: 1, overrides: {})
    @log = log
    @line_ending = line_ending
    @col_offset = col_offset
    @overrides = overrides
  end

  def row_prefix
    [nil] * col_offset
  end

  def to_csv_row(seed: nil)
    year = log.collection_start_year
    case year
    when 2024, 2025, 2026, 2027
      to_year_csv_row(year, seed:)
    else
      raise NotImplementedError "No mapping function implemented for year #{year}"
    end
  end

  def to_row
    year = log.collection_start_year
    send("to_#{year}_row")
  rescue NoMethodError
    raise NotImplementedError "No mapping function implemented for year #{year}"
  end

  def default_field_numbers_row(seed: nil)
    year = log.collection_start_year
    default_field_numbers_row_for_year(year, seed:)
  rescue NoMethodError
    raise NotImplementedError "No mapping function implemented for year #{year}"
  end

  def default_field_numbers
    year = log.collection_start_year
    send("default_#{year}_field_numbers")
  rescue NoMethodError
    raise NotImplementedError "No mapping function implemented for year #{year}"
  end

  def to_year_csv_row(year, seed: nil)
    unshuffled_row = send("to_#{year}_row")
    if seed
      row = unshuffled_row.shuffle(random: Random.new(seed))
      (row_prefix + row).flatten.join(",") + line_ending
    else
      (row_prefix + unshuffled_row).flatten.join(",") + line_ending
    end
  end

  def default_field_numbers_row_for_year(year, seed: nil)
    if seed
      ["Field number"] + send("default_#{year}_field_numbers").shuffle(random: Random.new(seed))
    else
      ["Field number"] + send("default_#{year}_field_numbers")
    end.flatten.join(",") + line_ending
  end

  def default_2024_field_numbers
    (1..130).to_a
  end

  def default_2025_field_numbers
    (1..129).to_a
  end

  def default_2026_field_numbers
    (1..BulkUpload::Lettings::Year2026::CsvParser::FIELDS).to_a
  end

  def default_2027_field_numbers
    (1..BulkUpload::Lettings::Year2027::CsvParser::FIELDS).to_a
  end

  def to_2027_row
    [
      overrides[:organisation_id] || log.owning_organisation&.old_visible_id, # 1
      overrides[:managing_organisation_id] || log.managing_organisation&.old_visible_id,
      log.assigned_to&.email,
      log.needstype,
      log.scheme&.id ? "S#{log.scheme&.id}" : "",
      log.location&.id,
      renewal,
      log.startdate&.day,
      log.startdate&.month,

      log.startdate&.strftime("%y"), # 10
      rent_type,
      log.irproduct_other,
      log.tenancycode,
      log.propcode,
      log.declaration,
      log.rsnvac,
      log.unitletas,
      log.uprn,
      log.address_line1&.tr(",", " "),

      log.address_line2&.tr(",", " "), # 20
      log.town_or_city&.tr(",", " "),
      log.county&.tr(",", " "),
      ((log.postcode_full || "").split(" ") || [""]).first,
      ((log.postcode_full || "").split(" ") || [""]).last,
      log.la,
      log.unittype_gn,
      log.wchair,
      log.beds,
      log.voiddate&.day,

      log.voiddate&.month, # 30
      log.voiddate&.strftime("%y"),
      log.mrcdate&.day,
      log.mrcdate&.month,
      log.mrcdate&.strftime("%y"),
      log.sheltered,
      log.joint,
      log.startertenancy,
      log.tenancy,
      log.tenancyother,

      log.tenancylength, # 40
      log.age1 || overrides[:age1],
      log.sexrab1,
      log.gender_same_as_sex1,
      log.gender_description1,
      log.ethnic,
      log.nationality_all_group,
      log.ecstat1,
      log.age2 || overrides[:age2],
      relat_number(log.relat2),

      log.sexrab2, # 50
      log.gender_same_as_sex2,
      log.gender_description2,
      log.ecstat2,
      log.age3 || overrides[:age3],
      relat_number(log.relat3),
      log.sexrab3,
      log.gender_same_as_sex3,
      log.gender_description3,
      log.ecstat3,

      log.age4 || overrides[:age4], # 60
      relat_number(log.relat4),
      log.sexrab4,
      log.gender_same_as_sex4,
      log.gender_description4,
      log.ecstat4,
      log.age5 || overrides[:age5],
      relat_number(log.relat5),
      log.sexrab5,
      log.gender_same_as_sex5,

      log.gender_description5, # 70
      log.ecstat5,
      log.age6 || overrides[:age6],
      relat_number(log.relat6),
      log.sexrab6,
      log.gender_same_as_sex6,
      log.gender_description6,
      log.ecstat6,
      log.age7 || overrides[:age7],
      relat_number(log.relat7),

      log.sexrab7, # 80
      log.gender_same_as_sex7,
      log.gender_description7,
      log.ecstat7,
      log.age8 || overrides[:age8],
      relat_number(log.relat8),
      log.sexrab8,
      log.gender_same_as_sex8,
      log.gender_description8,
      log.ecstat8,

      log.armedforces, # 90
      log.leftreg,
      log.reservist,
      log.preg_occ,
      log.housingneeds_a,
      log.housingneeds_b,
      log.housingneeds_c,
      log.housingneeds_f,
      log.housingneeds_g,
      log.housingneeds_h,

      overrides[:illness] || log.illness, # 100
      log.illness_type_1,
      log.illness_type_2,
      log.illness_type_3,
      log.illness_type_4,
      log.illness_type_5,
      log.illness_type_6,
      log.illness_type_7,
      log.illness_type_8,
      log.illness_type_9,

      log.illness_type_10, # 110
      log.layear,
      log.waityear,
      log.reason,
      log.reasonother,
      log.prevten,
      homeless,
      previous_postcode_known,
      ((log.ppostcode_full || "").split(" ") || [""]).first,
      ((log.ppostcode_full || "").split(" ") || [""]).last,

      log.prevloc, # 120
      log.reasonpref,
      log.rp_homeless,
      log.rp_insan_unsat,
      log.rp_medwel,
      log.rp_hardship,
      log.rp_dontknow,
      cbl,
      chr,
      cap,

      accessible_register, # 130
      log.owning_organisation.la? ? log.referral_register : nil,
      log.owning_organisation.prp? ? log.referral_register : nil,
      log.owning_organisation.prp? ? log.referral_noms : nil,
      log.owning_organisation.prp? ? log.referral_org : nil,
      net_income_known,
      log.incfreq,
      log.earnings,
      log.hb,
      log.benefits,

      log.household_charge, # 140
      log.period,
      log.brent,
      log.scharge,
      log.pscharge,
      log.supcharg,
      log.hbrentshortfall,
      log.tshortfall,
      log.owning_organisation.la? ? log.referral_org : nil,
    ]
  end

  def to_2026_row
    [
      overrides[:organisation_id] || log.owning_organisation&.old_visible_id, # 1
      overrides[:managing_organisation_id] || log.managing_organisation&.old_visible_id,
      log.assigned_to&.email,
      log.needstype,
      log.scheme&.id ? "S#{log.scheme&.id}" : "",
      log.location&.id,
      renewal,
      log.startdate&.day,
      log.startdate&.month,

      log.startdate&.strftime("%y"), # 10
      rent_type,
      log.irproduct_other,
      log.tenancycode,
      log.propcode,
      log.declaration,
      log.rsnvac,
      log.unitletas,
      log.uprn,
      log.address_line1&.tr(",", " "),

      log.address_line2&.tr(",", " "), # 20
      log.town_or_city&.tr(",", " "),
      log.county&.tr(",", " "),
      ((log.postcode_full || "").split(" ") || [""]).first,
      ((log.postcode_full || "").split(" ") || [""]).last,
      log.la,
      log.unittype_gn,
      log.wchair,
      log.beds,
      log.voiddate&.day,

      log.voiddate&.month, # 30
      log.voiddate&.strftime("%y"),
      log.mrcdate&.day,
      log.mrcdate&.month,
      log.mrcdate&.strftime("%y"),
      log.sheltered,
      log.joint,
      log.startertenancy,
      log.tenancy,
      log.tenancyother,

      log.tenancylength, # 40
      log.age1 || overrides[:age1],
      log.sexrab1,
      log.gender_same_as_sex1,
      log.gender_description1,
      log.ethnic,
      log.nationality_all_group,
      log.ecstat1,
      log.age2 || overrides[:age2],
      relat_number(log.relat2),

      log.sexrab2, # 50
      log.gender_same_as_sex2,
      log.gender_description2,
      log.ecstat2,
      log.age3 || overrides[:age3],
      relat_number(log.relat3),
      log.sexrab3,
      log.gender_same_as_sex3,
      log.gender_description3,
      log.ecstat3,

      log.age4 || overrides[:age4], # 60
      relat_number(log.relat4),
      log.sexrab4,
      log.gender_same_as_sex4,
      log.gender_description4,
      log.ecstat4,
      log.age5 || overrides[:age5],
      relat_number(log.relat5),
      log.sexrab5,
      log.gender_same_as_sex5,

      log.gender_description5, # 70
      log.ecstat5,
      log.age6 || overrides[:age6],
      relat_number(log.relat6),
      log.sexrab6,
      log.gender_same_as_sex6,
      log.gender_description6,
      log.ecstat6,
      log.age7 || overrides[:age7],
      relat_number(log.relat7),

      log.sexrab7, # 80
      log.gender_same_as_sex7,
      log.gender_description7,
      log.ecstat7,
      log.age8 || overrides[:age8],
      relat_number(log.relat8),
      log.sexrab8,
      log.gender_same_as_sex8,
      log.gender_description8,
      log.ecstat8,

      log.armedforces, # 90
      log.leftreg,
      log.reservist,
      log.preg_occ,
      log.housingneeds_a,
      log.housingneeds_b,
      log.housingneeds_c,
      log.housingneeds_f,
      log.housingneeds_g,
      log.housingneeds_h,

      overrides[:illness] || log.illness, # 100
      log.illness_type_1,
      log.illness_type_2,
      log.illness_type_3,
      log.illness_type_4,
      log.illness_type_5,
      log.illness_type_6,
      log.illness_type_7,
      log.illness_type_8,
      log.illness_type_9,

      log.illness_type_10, # 110
      log.layear,
      log.waityear,
      log.reason,
      log.reasonother,
      log.prevten,
      homeless,
      previous_postcode_known,
      ((log.ppostcode_full || "").split(" ") || [""]).first,
      ((log.ppostcode_full || "").split(" ") || [""]).last,

      log.prevloc, # 120
      log.reasonpref,
      log.rp_homeless,
      log.rp_insan_unsat,
      log.rp_medwel,
      log.rp_hardship,
      log.rp_dontknow,
      cbl,
      chr,
      cap,

      accessible_register, # 130
      log.owning_organisation.la? ? log.referral_register : nil,
      log.owning_organisation.prp? ? log.referral_register : nil,
      log.owning_organisation.prp? ? log.referral_noms : nil,
      log.owning_organisation.prp? ? log.referral_org : nil,
      net_income_known,
      log.incfreq,
      log.earnings,
      log.hb,
      log.benefits,

      log.household_charge, # 140
      log.period,
      log.brent,
      log.scharge,
      log.pscharge,
      log.supcharg,
      log.hbrentshortfall,
      log.tshortfall,
    ]
  end

  def to_2025_row
    [
      overrides[:organisation_id] || log.owning_organisation&.old_visible_id, # 1
      overrides[:managing_organisation_id] || log.managing_organisation&.old_visible_id,
      log.assigned_to&.email,
      log.needstype,
      log.scheme&.id ? "S#{log.scheme&.id}" : "",
      log.location&.id,
      renewal,
      log.startdate&.day,
      log.startdate&.month,
      log.startdate&.strftime("%y"), # 10

      rent_type,
      log.irproduct_other,
      log.tenancycode,
      log.propcode,
      log.declaration,
      log.rsnvac,
      log.unitletas,
      log.uprn,
      log.address_line1&.tr(",", " "),
      log.address_line2&.tr(",", " "), # 20

      log.town_or_city&.tr(",", " "),
      log.county&.tr(",", " "),
      ((log.postcode_full || "").split(" ") || [""]).first,
      ((log.postcode_full || "").split(" ") || [""]).last,
      log.la,
      log.unittype_gn,
      log.builtype,
      log.wchair,
      log.beds,
      log.voiddate&.day, # 30

      log.voiddate&.month,
      log.voiddate&.strftime("%y"),
      log.mrcdate&.day,
      log.mrcdate&.month,
      log.mrcdate&.strftime("%y"),
      log.sheltered,
      log.joint,
      log.startertenancy,
      log.tenancy,
      log.tenancyother, # 40

      log.tenancylength,
      log.age1 || overrides[:age1],
      log.sex1,
      log.ethnic,
      log.nationality_all_group,
      log.ecstat1,
      relat_number(log.relat2),
      log.age2 || overrides[:age2],
      log.sex2,
      log.ecstat2, # 50

      relat_number(log.relat3),
      log.age3 || overrides[:age3],
      log.sex3,
      log.ecstat3,
      relat_number(log.relat4),
      log.age4 || overrides[:age4],
      log.sex4,
      log.ecstat4,
      relat_number(log.relat5),
      log.age5 || overrides[:age5], # 60

      log.sex5,
      log.ecstat5,
      relat_number(log.relat6),
      log.age6 || overrides[:age6],
      log.sex6,
      log.ecstat6,
      relat_number(log.relat7),
      log.age7 || overrides[:age7],
      log.sex7,
      log.ecstat7, # 70

      relat_number(log.relat8),
      log.age8 || overrides[:age8],
      log.sex8,
      log.ecstat8,
      log.armedforces,
      log.leftreg,
      log.reservist,
      log.preg_occ,
      log.housingneeds_a,
      log.housingneeds_b, # 80

      log.housingneeds_c,
      log.housingneeds_f,
      log.housingneeds_g,
      log.housingneeds_h,
      overrides[:illness] || log.illness,
      log.illness_type_1,
      log.illness_type_2,
      log.illness_type_3,
      log.illness_type_4,
      log.illness_type_5, # 90

      log.illness_type_6,
      log.illness_type_7,
      log.illness_type_8,
      log.illness_type_9,
      log.illness_type_10,
      log.layear,
      log.waityear,
      log.reason,
      log.reasonother,
      log.prevten, # 100

      homeless,
      previous_postcode_known,
      ((log.ppostcode_full || "").split(" ") || [""]).first,
      ((log.ppostcode_full || "").split(" ") || [""]).last,
      log.prevloc,
      log.reasonpref,
      log.rp_homeless,
      log.rp_insan_unsat,
      log.rp_medwel,
      log.rp_hardship, # 110

      log.rp_dontknow,
      cbl,
      chr,
      cap,
      accessible_register,
      log.referral,
      net_income_known,
      log.incfreq,
      log.earnings,
      log.hb, # 120

      log.benefits,
      log.household_charge,
      log.period,
      log.brent,
      log.scharge,
      log.pscharge,
      log.supcharg,
      log.hbrentshortfall,
      log.tshortfall, # 129
    ]
  end

  def to_2024_row
    [
      overrides[:organisation_id] || log.owning_organisation&.old_visible_id, # 1
      overrides[:managing_organisation_id] || log.managing_organisation&.old_visible_id,
      log.assigned_to&.email,
      log.needstype,
      log.scheme&.id ? "S#{log.scheme&.id}" : "",
      log.location&.id,
      renewal,
      log.startdate&.day,
      log.startdate&.month,
      log.startdate&.strftime("%y"), # 10

      rent_type,
      log.irproduct_other,
      log.tenancycode,
      log.propcode,
      log.declaration,
      log.uprn,
      log.address_line1&.tr(",", " "),
      log.address_line2&.tr(",", " "),
      log.town_or_city&.tr(",", " "),
      log.county&.tr(",", " "), # 20

      ((log.postcode_full || "").split(" ") || [""]).first,
      ((log.postcode_full || "").split(" ") || [""]).last,
      log.la,
      log.rsnvac,
      log.unitletas,
      log.unittype_gn,
      log.builtype,
      log.wchair,
      log.beds,
      log.voiddate&.day, # 30

      log.voiddate&.month,
      log.voiddate&.strftime("%y"),
      log.mrcdate&.day,
      log.mrcdate&.month,
      log.mrcdate&.strftime("%y"),
      log.joint,
      log.startertenancy,
      log.tenancy,
      log.tenancyother,
      log.tenancylength, # 40

      log.sheltered,
      log.age1 || overrides[:age1],
      log.sex1,
      log.ethnic,
      log.nationality_all_group,
      log.ecstat1,
      log.relat2,
      log.age2 || overrides[:age2],
      log.sex2,
      log.ecstat2, # 50

      log.relat3,
      log.age3 || overrides[:age3],
      log.sex3,
      log.ecstat3,
      log.relat4,
      log.age4 || overrides[:age4],
      log.sex4,
      log.ecstat4,
      log.relat5,
      log.age5 || overrides[:age5], # 60

      log.sex5,
      log.ecstat5,
      log.relat6,
      log.age6 || overrides[:age6],
      log.sex6,
      log.ecstat6,
      log.relat7,
      log.age7 || overrides[:age7],
      log.sex7,
      log.ecstat7, # 70

      log.relat8,
      log.age8 || overrides[:age8],
      log.sex8,
      log.ecstat8,
      log.armedforces,
      log.leftreg,
      log.reservist,
      log.preg_occ,
      log.housingneeds_a,
      log.housingneeds_b, # 80

      log.housingneeds_c,
      log.housingneeds_f,
      log.housingneeds_g,
      log.housingneeds_h,
      overrides[:illness] || log.illness,
      log.illness_type_1,
      log.illness_type_2,
      log.illness_type_3,
      log.illness_type_4,
      log.illness_type_5, # 90

      log.illness_type_6,
      log.illness_type_7,
      log.illness_type_8,
      log.illness_type_9,
      log.illness_type_10,
      log.layear,
      log.waityear,
      log.reason,
      log.reasonother,
      log.prevten, # 100

      homeless,
      previous_postcode_known,
      ((log.ppostcode_full || "").split(" ") || [""]).first,
      ((log.ppostcode_full || "").split(" ") || [""]).last,
      log.prevloc,
      log.reasonpref,
      log.rp_homeless,
      log.rp_insan_unsat,
      log.rp_medwel,
      log.rp_hardship, # 110

      log.rp_dontknow,
      cbl,
      chr,
      cap,
      accessible_register,
      log.referral,
      net_income_known,
      log.incfreq,
      log.earnings,
      log.hb, # 120

      log.benefits,
      log.household_charge,
      log.period,
      log.chcharge,
      log.brent,
      log.scharge,
      log.pscharge,
      log.supcharg,
      log.hbrentshortfall,
      log.tshortfall, # 130
    ]
  end

  def custom_field_numbers_row(seed: nil, field_numbers: nil)
    if seed
      ["Field number"] + field_numbers.shuffle(random: Random.new(seed))
    else
      ["Field number"] + field_numbers
    end.flatten.join(",") + line_ending
  end

  def to_custom_csv_row(seed: nil, field_values: nil)
    row = seed ? field_values.shuffle(random: Random.new(seed)) : field_values
    (row_prefix + row).flatten.join(",") + line_ending
  end

private

  def renewal
    checkbox_value(log.renewal)
  end

  def london_affordable_rent
    case log.renttype
    when LettingsLog::RENT_TYPE[:london_affordable_rent]
      1
    end
  end

  def intermediate_rent_type
    case log.renttype
    when LettingsLog::RENT_TYPE[:rent_to_buy]
      1
    when LettingsLog::RENT_TYPE[:london_living_rent]
      2
    when LettingsLog::RENT_TYPE[:other_intermediate_rent_product]
      3
    end
  end

  def rent_type
    LettingsLog::RENTTYPE_DETAIL_MAPPING[log.rent_type]
  end

  def leftreg
    case log.leftreg
    when 3
      3
    when 1
      4
    when 2
      5
    when 0
      6
    end
  end

  def net_income_known
    case log.net_income_known
    when 0
      1
    when 1
      2
    when 2
      4
    end
  end

  def previous_postcode_known
    checkbox_value(log.ppcodenk)
  end

  def homeless
    case log.homeless
    when 1
      1
    when 11
      12
    end
  end

  def cbl
    checkbox_value(log.cbl)
  end

  def chr
    checkbox_value(log.chr)
  end

  def cap
    checkbox_value(log.cap)
  end

  def accessible_register
    checkbox_value(log.accessible_register)
  end

  def checkbox_value(field)
    case field
    when 0
      2
    when 1
      1
    end
  end

  def hhregres
    if log.hhregres == 1
      log.hhregresstill
    else
      log.hhregres
    end
  end

  def relat_number(value)
    case value
    when "P"
      1
    when "R"
      3
    when "C", "X"
      2
    end
  end
end
