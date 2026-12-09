class BulkUpload::Lettings::Year2027::RowParser
  include ActiveModel::Model
  include ActiveModel::Attributes
  include InterruptionScreenHelper
  include FormattingHelper

  QUESTIONS = {
    field_1: "Which organisation owns this property?",
    field_2: "Which organisation manages this letting?",
    field_3: "What is the CORE username of the account this letting log should be assigned to?",
    field_4: "What is the needs type?",
    field_5: "What scheme does this letting belong to?",
    field_6: "Which location is this letting for?",
    field_7: "Is this letting a renewal of social housing to the same tenant in the same property?",
    field_8: "What is the tenancy start date? - day DD?",
    field_9: "What is the tenancy start date? - month MM?",
    field_10: "What is the tenancy start date? - year YY?",
    field_11: "What is the rent type?",
    field_12: "Which 'Other' type of Intermediate Rent is this letting?",
    field_13: "What is the tenant code?",
    field_14: "What is the property reference?",
    field_15: "Has the tenant seen or been given access to the MHCLG privacy notice?",
    field_16: "What is the reason for the property being vacant?",
    field_17: "What type was the property most recently let as?",
    field_18: "If known, provide this property’s UPRN",
    field_19: "Address Line 1",
    field_20: "Address Line 2",
    field_21: "Town or city",
    field_22: "County",
    field_23: "Part 1 of the property's postcode",
    field_24: "Part 2 of the property's postcode",
    field_25: "What is the property's local authority?",
    field_26: "What type of unit is the property?",
    field_27: "Is the property built or adapted to wheelchair-user standards?",
    field_28: "How many bedrooms does the property have?",
    field_29: "What is the void date? - day DD",
    field_30: "What is the void date? - month MM",
    field_31: "What is the void date? - year YY",
    field_32: "What date were any major repairs completed on? - day DD",
    field_33: "What date were any major repairs completed on? - month MM",
    field_34: "What date were any major repairs completed on? - year YY",
    field_35: "Is this property older people's housing?",
    field_36: "Is this a joint tenancy?",
    field_37: "Is this a starter tenancy?",
    field_38: "What is the type of tenancy?",
    field_39: "If 'Other', what is the type of tenancy?",
    field_40: "What is the length of the fixed-term tenancy to the nearest year?",
    field_41: "What is the lead tenant’s age?",
    field_42: "What is the lead tenant's sex?",
    field_43: "Is the gender the lead tenant identifies with the same as their sex registered at birth?",
    field_44: "If 'No', enter lead tenant's gender identity",
    field_45: "Which of these best describes the lead tenant's ethnic background?",
    field_46: "What is the lead tenant’s nationality?",
    field_47: "Which of these best describes the lead tenant’s working situation?",
    field_48: "What is person 2's age?",
    field_49: "Is person 2 the partner of the lead tenant?",
    field_50: "What is person 2's sex?",
    field_51: "Is the gender the person 2 identifies with the same as their sex registered at birth?",
    field_52: "If 'No', enter person 2's gender identity",
    field_53: "Which of these best describes person 2's working situation?",
    field_54: "What is person 3's age?",
    field_55: "Is person 3 the partner of the lead tenant?",
    field_56: "What is person 3's sex?",
    field_57: "Is the gender the person 3 identifies with the same as their sex registered at birth?",
    field_58: "If 'No', enter person 3's gender identity",
    field_59: "Which of these best describes person 3's working situation?",
    field_60: "What is person 4's age?",
    field_61: "Is person 4 the partner of the lead tenant?",
    field_62: "What is person 4's sex?",
    field_63: "Is the gender the person 4 identifies with the same as their sex registered at birth?",
    field_64: "If 'No', enter person 4's gender identity",
    field_65: "Which of these best describes person 4's working situation?",
    field_66: "What is person 5's age?",
    field_67: "Is person 5 the partner of the lead tenant?",
    field_68: "What is person 5's sex?",
    field_69: "Is the gender the person 5 identifies with the same as their sex registered at birth?",
    field_70: "If 'No', enter person 5's gender identity",
    field_71: "Which of these best describes person 5's working situation?",
    field_72: "What is person 6's age?",
    field_73: "Is person 6 the partner of the lead tenant?",
    field_74: "What is person 6's sex?",
    field_75: "Is the gender the person 6 identifies with the same as their sex registered at birth?",
    field_76: "If 'No', enter person 6's gender identity",
    field_77: "Which of these best describes person 6's working situation?",
    field_78: "What is person 7's age?",
    field_79: "Is person 7 the partner of the lead tenant?",
    field_80: "What is person 7's sex?",
    field_81: "Is the gender the person 7 identifies with the same as their sex registered at birth?",
    field_82: "If 'No', enter person 7's gender identity",
    field_83: "Which of these best describes person 7's working situation?",
    field_84: "What is person 8's age?",
    field_85: "Is person 8 the partner of the lead tenant?",
    field_86: "What is person 8's sex?",
    field_87: "Is the gender the person 8 identifies with the same as their sex registered at birth?",
    field_88: "If 'No', enter person 8's gender identity",
    field_89: "Which of these best describes person 8's working situation?",
    field_90: "Does anybody in the household have links to the UK armed forces?",
    field_91: "Is this person still serving in the UK armed forces?",
    field_92: "Was this person seriously injured or ill as a result of serving in the UK armed forces?",
    field_93: "Is anybody in the household pregnant?",
    field_94: "Disabled access needs — a) Fully wheelchair-accessible housing",
    field_95: "Disabled access needs — b) Wheelchair access to essential rooms",
    field_96: "Disabled access needs — c) Level access housing",
    field_97: "Disabled access needs — f) Other disabled access needs",
    field_98: "Disabled access needs — g) No disabled access needs",
    field_99: "Disabled access needs — h) Don’t know",
    field_100: "Does anybody in the household have a physical or mental health condition (or other illness) expected to last 12 months or more?",
    field_101: "Does this person's condition affect their dexterity?",
    field_102: "Does this person's condition affect their learning or understanding or concentrating?",
    field_103: "Does this person's condition affect their hearing?",
    field_104: "Does this person's condition affect their memory?",
    field_105: "Does this person's condition affect their mental health?",
    field_106: "Does this person's condition affect their mobility?",
    field_107: "Does this person's condition affect them socially or behaviourally?",
    field_108: "Does this person's condition affect their stamina or breathing or fatigue?",
    field_109: "Does this person's condition affect their vision?",
    field_110: "Does this person's condition affect them in another way?",
    field_111: "How long has the household continuously lived in the local authority area of the new letting?",
    field_112: "How long has the household been on the local authority housing register (or waiting list) for the area of the new letting?",
    field_113: "What is the tenant’s main reason for the household leaving their last settled home?",
    field_114: "If 'Other', what was the main reason for leaving their last settled home?",
    field_115: "Where was the household immediately before this letting?",
    field_116: "Did the household experience homelessness immediately before this letting?",
    field_117: "Do you know the postcode of the household's last settled home?",
    field_118: "Part 1 of postcode of last settled home",
    field_119: "Part 2 of postcode of last settled home",
    field_120: "What is the local authority of the household's last settled home?",
    field_121: "Was the household given 'reasonable preference' by the local authority?",
    field_122: "Reasonable preference reason — They were homeless or about to lose their home (within 56 days)",
    field_123: "Reasonable preference reason — They were living in unsanitary, overcrowded or unsatisfactory housing",
    field_124: "Reasonable preference reason — They needed to move due to medical and welfare reasons (including disability)",
    field_125: "Reasonable preference reason — They needed to move to avoid hardship to themselves or others",
    field_126: "Reasonable preference reason — Don't know",
    field_127: "How was this letting allocated? — Choice based Lettings (CBL)",
    field_128: "How was this letting allocated? — Common Allocations Policy (CAP)",
    field_129: "How was this letting allocated? — Common Housing Register (CHR)",
    field_130: "How was this letting allocated? — Accessible Housing Register",
    field_131: "What was the source of referral for this letting? - LA properties part 1",
    field_132: "What was the source of referral for this letting? - PRP properties part 1",
    field_133: "What was the source of referral for this letting? - PRP properties part 2",
    field_134: "What was the source of referral for this letting? - PRP properties part 3",
    field_135: "Do you know the household's combined total income after tax?",
    field_136: "How often does the household receive income?",
    field_137: "How much income does the household have in total?",
    field_138: "Is the tenant likely to be receiving any of these housing-related benefits?",
    field_139: "How much of the household's income is from Universal Credit, state pensions or benefits?",
    field_140: "Does the household pay rent or other charges for the accommodation?",
    field_141: "How often does the household pay rent and other charges?",
    field_142: "What is the basic rent?",
    field_143: "What is the service charge?",
    field_144: "What is the personal service charge?",
    field_145: "What is the support charge?",
    field_146: "After the household has received any housing-related benefits, will they still need to pay for rent and charges?",
    field_147: "What do you expect the outstanding amount to be?",
    field_148: "What was the source of referral for this letting? - LA properties part 2",
  }.freeze

  RENT_TYPE_BU_MAPPING = {
    1 => 0,
    2 => 1,
    3 => 2,
    4 => 3,
    5 => 4,
    6 => 5,
    7 => 6,
    8 => 7,
  }.freeze

  ERROR_BASE_KEY = "validations.lettings.2027.bulk_upload".freeze

  CASE_INSENSITIVE_FIELDS = [
    :field_41, # What is the lead tenant's age?
    :field_48, # What is person 2's age?
    :field_54, # What is person 3's age?
    :field_60, # What is person 4's age?
    :field_66, # What is person 5's age?
    :field_72, # What is person 6's age?
    :field_78, # What is person 7's age?
    :field_84, # What is person 8's age?

    :field_42, # What is the lead tenant's sex?
    :field_50, # What is person 2's sex?
    :field_56, # What is person 3's sex?
    :field_62, # What is person 4's sex?
    :field_68, # What is person 5's sex?
    :field_74, # What is person 6's sex?
    :field_80, # What is person 7's sex?
    :field_86, # What is person 8's sex?
  ].freeze

  attribute :bulk_upload
  attribute :block_log_creation, :boolean, default: -> { false }

  attribute :field_blank

  attribute :field_1, :string
  attribute :field_2, :string
  attribute :field_3, :string
  attribute :field_4, :integer
  attribute :field_5, :string
  attribute :field_6, :string
  attribute :field_7, :integer
  attribute :field_8, :integer
  attribute :field_9, :integer
  attribute :field_10, :integer
  attribute :field_11, :integer
  attribute :field_12, :string
  attribute :field_13, :string
  attribute :field_14, :string
  attribute :field_15, :integer
  attribute :field_16, :integer
  attribute :field_17, :integer
  attribute :field_18, :string
  attribute :field_19, :string
  attribute :field_20, :string
  attribute :field_21, :string
  attribute :field_22, :string
  attribute :field_23, :string
  attribute :field_24, :string
  attribute :field_25, :string
  attribute :field_26, :integer
  attribute :field_27, :integer
  attribute :field_28, :integer
  attribute :field_29, :integer
  attribute :field_30, :integer
  attribute :field_31, :integer
  attribute :field_32, :integer
  attribute :field_33, :integer
  attribute :field_34, :integer
  attribute :field_35, :integer
  attribute :field_36, :integer
  attribute :field_37, :integer
  attribute :field_38, :integer
  attribute :field_39, :string
  attribute :field_40, :integer
  attribute :field_41, :string
  attribute :field_42, :string
  attribute :field_43, :string
  attribute :field_44, :string
  attribute :field_45, :integer
  attribute :field_46, :integer
  attribute :field_47, :integer
  attribute :field_48, :string
  attribute :field_49, :integer
  attribute :field_50, :string
  attribute :field_51, :string
  attribute :field_52, :string
  attribute :field_53, :integer
  attribute :field_54, :string
  attribute :field_55, :integer
  attribute :field_56, :string
  attribute :field_57, :string
  attribute :field_58, :string
  attribute :field_59, :integer
  attribute :field_60, :string
  attribute :field_61, :integer
  attribute :field_62, :string
  attribute :field_63, :string
  attribute :field_64, :string
  attribute :field_65, :integer
  attribute :field_66, :string
  attribute :field_67, :integer
  attribute :field_68, :string
  attribute :field_69, :integer
  attribute :field_70, :string
  attribute :field_71, :integer
  attribute :field_72, :string
  attribute :field_73, :integer
  attribute :field_74, :string
  attribute :field_75, :integer
  attribute :field_76, :string
  attribute :field_77, :integer
  attribute :field_78, :string
  attribute :field_79, :integer
  attribute :field_80, :string
  attribute :field_81, :integer
  attribute :field_82, :string
  attribute :field_83, :integer
  attribute :field_84, :string
  attribute :field_85, :integer
  attribute :field_86, :string
  attribute :field_87, :integer
  attribute :field_88, :string
  attribute :field_89, :integer
  attribute :field_90, :integer
  attribute :field_91, :integer
  attribute :field_92, :integer
  attribute :field_93, :integer
  attribute :field_94, :integer
  attribute :field_95, :integer
  attribute :field_96, :integer
  attribute :field_97, :integer
  attribute :field_98, :integer
  attribute :field_99, :integer
  attribute :field_100, :integer
  attribute :field_101, :integer
  attribute :field_102, :integer
  attribute :field_103, :integer
  attribute :field_104, :integer
  attribute :field_105, :integer
  attribute :field_106, :integer
  attribute :field_107, :integer
  attribute :field_108, :integer
  attribute :field_109, :integer
  attribute :field_110, :integer
  attribute :field_111, :integer
  attribute :field_112, :integer
  attribute :field_113, :integer
  attribute :field_114, :string
  attribute :field_115, :integer
  attribute :field_116, :integer
  attribute :field_117, :integer
  attribute :field_118, :string
  attribute :field_119, :string
  attribute :field_120, :string
  attribute :field_121, :integer
  attribute :field_122, :integer
  attribute :field_123, :integer
  attribute :field_124, :integer
  attribute :field_125, :integer
  attribute :field_126, :integer
  attribute :field_127, :integer
  attribute :field_128, :integer
  attribute :field_129, :integer
  attribute :field_130, :integer
  attribute :field_131, :integer
  attribute :field_132, :integer
  attribute :field_133, :integer
  attribute :field_134, :integer
  attribute :field_135, :integer
  attribute :field_136, :integer
  attribute :field_137, :decimal
  attribute :field_138, :integer
  attribute :field_139, :integer
  attribute :field_140, :integer
  attribute :field_141, :integer
  attribute :field_142, :decimal
  attribute :field_143, :decimal
  attribute :field_144, :decimal
  attribute :field_145, :decimal
  attribute :field_146, :integer
  attribute :field_147, :decimal
  attribute :field_148, :integer

  validate :validate_valid_radio_option, on: :before_log

  validates :field_11,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "rent type."),
              category: :setup,
            },
            inclusion: {
              in: (1..8).to_a,
              message: I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: "rent type."),
              unless: -> { field_11.blank? },
              category: :setup,
            },
            on: :after_log

  validates :field_7,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "property renewal."),
              category: :setup,
            },
            on: :after_log

  validates :field_8,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "tenancy start date (day)."),
              category: :setup,
            },
            on: :after_log

  validates :field_9,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "tenancy start date (month)."),
              category: :setup,
            },
            on: :after_log

  validates :field_10,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "tenancy start date (year)."),
              category: :setup,
            },
            format: {
              with: /\A(\d{2}|\d{4})\z/,
              message: I18n.t("#{ERROR_BASE_KEY}.startdate.year_not_two_or_four_digits"),
              category: :setup,
              unless: -> { field_10.blank? },
            },
            on: :after_log

  validates :field_5,
            presence: {
              if: proc { supported_housing? },
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "scheme code."),
              category: :setup,
            },
            on: :after_log

  validates :field_6,
            presence: {
              if: proc { supported_housing? },
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "location code."),
              category: :setup,
            },
            on: :after_log

  validates :field_127,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "was the letting made under the Choice-Based Lettings (CBL)?"),
              category: :not_answered,
            },
            inclusion: {
              in: [1, 2],
              message: I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: "was the letting made under the Choice-Based Lettings (CBL)?"),
              if: -> { field_127.present? },
            },
            on: :after_log

  validates :field_128,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "was the letting made under the Common Allocation Policy (CAP)?"),
              category: :not_answered,
            },
            inclusion: {
              in: [1, 2],
              message: I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: "was the letting made under the Common Allocation Policy (CAP)?"),
              if: -> { field_128.present? },
            },
            on: :after_log

  validates :field_129,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "was the letting made under the Common Housing Register (CHR)?"),
              category: :not_answered,
            },
            inclusion: {
              in: [1, 2],
              message: I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: "was the letting made under the Common Housing Register (CHR)?"),
              if: -> { field_129.present? },
            },
            on: :after_log

  validates :field_130,
            presence: {
              message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "was the letting made under the Accessible Register?"),
              category: :not_answered,
            },
            inclusion: {
              in: [1, 2],
              message: I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: "was the letting made under the Accessible Register?"),
              if: -> { field_130.present? },
            },
            on: :after_log

  validates :field_41, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 1) }, on: :after_log
  validates :field_48, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 2) }, on: :after_log, if: proc { details_known?(2).zero? }
  validates :field_54, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 3) }, on: :after_log, if: proc { details_known?(3).zero? }
  validates :field_60, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 4) }, on: :after_log, if: proc { details_known?(4).zero? }
  validates :field_66, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 5) }, on: :after_log, if: proc { details_known?(5).zero? }
  validates :field_72, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 6) }, on: :after_log, if: proc { details_known?(6).zero? }
  validates :field_78, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 7) }, on: :after_log, if: proc { details_known?(7).zero? }
  validates :field_84, format: { with: /\A\d{1,3}\z|\AR\z/, message: I18n.t("#{ERROR_BASE_KEY}.age.invalid", person_num: 8) }, on: :after_log, if: proc { details_known?(8).zero? }

  validate :validate_needs_type_present, on: :after_log
  validate :validate_data_types, on: :after_log
  validate :validate_relevant_collection_window, on: :after_log
  validate :validate_leaving_reason_for_renewal, on: :after_log
  validate :validate_only_one_housing_needs_type, on: :after_log
  validate :validate_no_disabled_needs_conjunction, on: :after_log
  validate :validate_dont_know_disabled_needs_conjunction, on: :after_log
  validate :validate_no_and_dont_know_disabled_needs_conjunction, on: :after_log
  validate :validate_disabled_access_needs_values, on: :after_log
  validate :validate_no_housing_needs_questions_answered, on: :after_log
  validate :validate_reasonable_preference_homeless, on: :after_log
  validate :validate_reasonable_preference_dont_know, on: :after_log
  validate :validate_condition_effects, on: :after_log
  validate :validate_if_log_already_exists, on: :after_log, if: -> { FeatureToggle.bulk_upload_duplicate_log_check_enabled? }
  validate :validate_referral_fields, on: :after_log

  validate :validate_owning_org_data_given, on: :after_log
  validate :validate_owning_org_exists, on: :after_log
  validate :validate_owning_org_owns_stock, on: :after_log
  validate :validate_owning_org_permitted, on: :after_log

  validate :validate_managing_org_data_given, on: :after_log
  validate :validate_managing_org_exists, on: :after_log
  validate :validate_managing_org_related, on: :after_log

  validate :validate_related_scheme_exists, on: :after_log
  validate :validate_related_location_exists, on: :after_log

  validate :validate_assigned_to_exists, on: :after_log
  validate :validate_assigned_to_related, on: :after_log
  validate :validate_assigned_to_when_support, on: :after_log
  validate :validate_all_charges_given, on: :after_log

  validate :validate_uprn_exists_if_any_key_address_fields_are_blank, on: :after_log, unless: :scheme_has_confidential_information?
  validate :validate_address_fields, on: :after_log, unless: :scheme_has_confidential_information?

  validate :validate_nationality, on: :after_log
  validate :validate_reasonpref_reason_values, on: :after_log
  validate :validate_prevten_value_when_renewal, on: :after_log

  validate :validate_nulls, on: :after_log

  def self.question_for_field(field)
    QUESTIONS[field]
  end

  def valid?
    return @valid if @valid

    errors.clear

    return @valid = true if blank_row?

    normalise_case_insensitive_fields

    super(:before_log)
    @before_errors = errors.dup

    log.valid?

    super(:after_log)
    errors.merge!(@before_errors)

    log.errors.each do |error|
      fields = field_mapping_for_errors[error.attribute] || []

      fields.each do |field|
        next if errors.include?(field)
        next if error.type == :skip_bu_error

        question = log.form.get_question(error.attribute, log)

        if question.present? && setup_question?(question)
          errors.add(field, error.message, category: :setup)
        else
          errors.add(field, error.message)
        end
      end
    end

    validate_incomplete_soft_validations

    add_errors_for_invalid_fields

    @valid = errors.blank?
  end

  def blank_row?
    attribute_set
      .to_hash
      .reject { |k, _| %w[bulk_upload block_log_creation field_blank].include?(k) }
      .values
      .reject(&:blank?)
      .compact
      .empty?
  end

  def log
    @log ||= LettingsLog.new(attributes_for_log)
  end

  # Will send a "Bulk upload failed" email rather than an "Errors in bulk upload" email.
  # The body of the "Bulk upload failed" email says there are errors in the setup section,
  # so only use this method for setup section errors.
  def block_log_creation!
    self.block_log_creation = true
  end

  def block_log_creation?
    block_log_creation
  end

  def inspect
    "#<BulkUpload::Lettings::Year2027::RowParser:#{object_id}>"
  end

  def tenant_code
    field_13
  end

  def property_ref
    field_14
  end

  def log_already_exists?
    return false if blank_row?

    @log_already_exists ||= LettingsLog
      .where(status: %w[not_started in_progress completed])
      .exists?(duplicate_check_fields.index_with { |field| log.public_send(field) })
  end

  def spreadsheet_duplicate_hash
    hash = attributes.slice(
      "field_1",   # owning org
      "field_8",   # startdate
      "field_9",   # startdate
      "field_10",  # startdate
      "field_13",  # tenancycode
      "field_18",  # uprn
      "field_19",  # address_line1
      "field_23",  # postcode first half
      "field_24",  # postcode second half
      "field_41",  # age1
      "field_42",  # sexrab1
      "field_47",  # ecstat1
    )
    if [field_142, field_143, field_144, field_145].all?(&:present?)
      hash.merge({ "tcharge" => [field_142, field_143, field_144, field_145].sum })
    else
      hash
    end
  end

  def add_duplicate_found_in_spreadsheet_errors
    spreadsheet_duplicate_hash.each_key do |field|
      if field == "tcharge"
        %w[field_142 field_143 field_144 field_145].each do |sub_field|
          errors.add(sub_field, I18n.t("#{ERROR_BASE_KEY}.spreadsheet_dupe"), category: :setup)
        end
      else
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.spreadsheet_dupe"), category: :setup)
      end
    end
  end

  def add_invalid_field(field)
    invalid_fields << field
  end

private

  def normalise_case_insensitive_fields
    CASE_INSENSITIVE_FIELDS.each do |field|
      value = send(field)
      send("#{field}=", value.upcase) if value.present?
    end
  end

  def validate_valid_radio_option
    log.attributes.each_key do |question_id|
      question = log.form.get_question(question_id, log)

      next unless question&.type == "radio"
      next if log[question_id].blank? || question.answer_options.key?(log[question_id].to_s) || !question.page.routed_to?(log, nil)

      fields = field_mapping_for_errors[question_id.to_sym] || []

      fields.each do |field|
        if setup_question?(question)
          errors.add(field, I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: format_ending(QUESTIONS[field])), category: :setup)
        else
          errors.add(field, I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: format_ending(QUESTIONS[field])))
        end
      end
    end
  end

  def validate_assigned_to_exists
    return if field_3.blank?

    unless assigned_to
      errors.add(:field_3, I18n.t("#{ERROR_BASE_KEY}.assigned_to.not_found"))
    end
  end

  def validate_assigned_to_when_support
    if field_3.blank? && bulk_upload.user.support?
      errors.add(:field_3, category: :setup, message: I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "what is the CORE username of the account this letting log should be assigned to?"))
    end
  end

  def validate_assigned_to_related
    return unless assigned_to
    return if assigned_to.organisation == owning_organisation || assigned_to.organisation == managing_organisation
    return if assigned_to.organisation == owning_organisation&.absorbing_organisation || assigned_to.organisation == managing_organisation&.absorbing_organisation

    block_log_creation!
    errors.add(:field_3, I18n.t("#{ERROR_BASE_KEY}.assigned_to.organisation_not_related"))
  end

  def assigned_to
    @assigned_to ||= User.where("lower(email) = ?", field_3&.downcase).first
  end

  def validate_uprn_exists_if_any_key_address_fields_are_blank
    if field_18.blank? && !key_address_fields_provided?
      %i[field_19 field_21 field_23 field_24].each do |field|
        errors.add(field, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.address.not_answered"))) if send(field).blank?
      end
      errors.add(:field_18, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.address.not_answered", question: "UPRN.")))
    end
  end

  def key_address_fields_provided?
    field_19.present? && field_21.present? && postcode_full.present?
  end

  def validate_address_fields
    if field_18.blank? || log.errors.attribute_names.include?(:uprn)
      if field_19.blank? && errors[:field_19].blank?
        errors.add(:field_19, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "address line 1.")))
      end

      if field_21.blank? && errors[:field_21].blank?
        errors.add(:field_21, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "town or city.")))
      end

      if field_23.blank? && errors[:field_23].blank?
        errors.add(:field_23, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "part 1 of postcode.")))
      end

      if field_24.blank? && errors[:field_24].blank?
        errors.add(:field_24, with_confidential_scheme_suffix(I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "part 2 of postcode.")))
      end
    end
  end

  def with_confidential_scheme_suffix(message)
    "#{message} #{I18n.t("#{ERROR_BASE_KEY}.address.confidential_scheme_suffix")}"
  end

  def validate_incomplete_soft_validations
    routed_to_soft_validation_questions = log.form.questions.filter { |q| q.type == "interruption_screen" && q.page.routed_to?(log, nil) }.compact
    routed_to_soft_validation_questions.each do |question|
      next if question.completed?(log)

      question.page.interruption_screen_question_ids.each do |interruption_screen_question_id|
        next if log.form.questions.none? { |q| q.id == interruption_screen_question_id && q.page.routed_to?(log, nil) }

        field_mapping_for_errors[interruption_screen_question_id.to_sym]&.each do |field|
          if errors.none? { |e| field_mapping_for_errors[interruption_screen_question_id.to_sym].include?(e.attribute) }
            error_message = [display_title_text(question.page.title_text, log), display_informative_text(question.page.informative_text, log)].reject(&:empty?).join(" ")
            errors.add(field, message: error_message, category: :soft_validation)
          end
        end
      end
    end
  end

  def validate_nationality
    if field_46.present? && !valid_nationality_options.include?(field_46.to_s)
      errors.add(:field_46, I18n.t("#{ERROR_BASE_KEY}.nationality.invalid"))
    end
  end

  def validate_reasonpref_reason_values
    valid_reasonpref_reason_options = %w[0 1]
    %w[field_122 field_123 field_124 field_125 field_126].each do |field|
      next unless send(field).present? && !valid_reasonpref_reason_options.include?(send(field).to_s)

      question_text = QUESTIONS[field.to_sym]
      question_text[0] = question_text[0].downcase
      errors.add(field.to_sym, I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: question_text))
    end
  end

  def validate_prevten_value_when_renewal
    return unless renewal?
    return if field_115.blank? || [6, 30, 31, 32, 33, 34, 35, 38].include?(field_115)

    errors.add(:field_115, I18n.t("#{ERROR_BASE_KEY}.prevten.invalid"))
  end

  def duplicate_check_fields
    [
      "startdate",
      "age1",
      "sexrab1",
      "ecstat1",
      "owning_organisation",
      "tcharge",
      "postcode_full",
      "address_line1",
      "uprn",
      "tenancycode",
      log.chcharge.present? ? "chcharge" : nil,
    ].compact
  end

  def validate_needs_type_present
    if field_4.blank?
      errors.add(:field_4, I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "needs type."), category: :setup)
    end
  end

  def validate_no_and_dont_know_disabled_needs_conjunction
    if field_98 == 1 && field_99 == 1
      errors.add(:field_98, I18n.t("#{ERROR_BASE_KEY}.housingneeds.no_and_dont_know_disabled_needs_conjunction"))
      errors.add(:field_99, I18n.t("#{ERROR_BASE_KEY}.housingneeds.no_and_dont_know_disabled_needs_conjunction"))
    end
  end

  def validate_dont_know_disabled_needs_conjunction
    if field_99 == 1 && [field_94, field_95, field_96, field_97].count(1).positive?
      %i[field_99 field_94 field_95 field_96 field_97].each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.housingneeds.dont_know_disabled_needs_conjunction")) if send(field) == 1
      end
    end
  end

  def validate_no_disabled_needs_conjunction
    if field_98 == 1 && [field_94, field_95, field_96, field_97].count(1).positive?
      %i[field_98 field_94 field_95 field_96 field_97].each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.housingneeds.no_disabled_needs_conjunction")) if send(field) == 1
      end
    end
  end

  def validate_only_one_housing_needs_type
    if [field_94, field_95, field_96].count(1) > 1
      %i[field_94 field_95 field_96].each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.housingneeds_type.only_one_option_permitted")) if send(field) == 1
      end
    end
  end

  def validate_no_housing_needs_questions_answered
    return if [field_94, field_95, field_96, field_97, field_98, field_99].include?(1)

    {
      field_98: "anybody with disabled access needs.",
      field_97: "other access needs.",
      field_96: "disabled access needs type.",
      field_95: "disabled access needs type.",
      field_94: "disabled access needs type.",
    }.each do |field, question|
      errors.add(field, I18n.t("#{ERROR_BASE_KEY}.not_answered", question:)) unless errors.include?(field)
    end
  end

  def validate_disabled_access_needs_values
    %i[field_94 field_95 field_96 field_97 field_98 field_99].each do |field|
      value = send(field)
      next if value.blank? || [0, 1].include?(value)

      errors.add(field, I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: format_ending(QUESTIONS[field])))
    end
  end

  def validate_reasonable_preference_dont_know
    if rp_dontknow_conflict?
      errors.add(:field_126, I18n.t("#{ERROR_BASE_KEY}.reasonpref.conflict.dont_know"))
      %i[field_122 field_123 field_124 field_125].each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.reasonpref.conflict.other")) if send(field) == 1
      end
    end
  end

  def validate_reasonable_preference_homeless
    reason_fields = %i[field_122 field_123 field_124 field_125 field_126]
    if field_121 == 1 && reason_fields.all? { |field| attributes[field.to_s].blank? }
      reason_fields.each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "reason for reasonable preference."))
      end
    end
  end

  def validate_condition_effects
    illness_option_fields = %i[field_109 field_103 field_106 field_101 field_102 field_104 field_105 field_108 field_107 field_110]
    if household_no_illness?
      illness_option_fields.each do |field|
        if attributes[field.to_s] == 1
          errors.add(field, I18n.t("#{ERROR_BASE_KEY}.condition_effects.no_choices"))
        end
      end
    elsif illness_option_fields.all? { |field| attributes[field.to_s].blank? }
      illness_option_fields.each do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "how is person affected by condition or illness."))
      end
    end
  end

  def household_no_illness?
    field_100 != 1
  end

  def validate_leaving_reason_for_renewal
    if renewal? && ![50, 51, 52, 53].include?(field_113)
      errors.add(:field_113, I18n.t("#{ERROR_BASE_KEY}.reason.renewal_reason_needed"))
    end
  end

  def general_needs?
    field_4 == 1
  end

  def supported_housing?
    field_4 == 2
  end

  def renewal?
    field_7 == 1
  end

  def validate_relevant_collection_window
    return if startdate.blank? || bulk_upload.form.blank?

    unless bulk_upload.form.valid_start_date_for_form?(startdate)
      errors.add(:field_8, I18n.t("#{ERROR_BASE_KEY}.startdate.outside_collection_window", year_combo: bulk_upload.year_combo, start_year: bulk_upload.year, end_year: bulk_upload.end_year), category: :setup)
      errors.add(:field_9, I18n.t("#{ERROR_BASE_KEY}.startdate.outside_collection_window", year_combo: bulk_upload.year_combo, start_year: bulk_upload.year, end_year: bulk_upload.end_year), category: :setup)
      errors.add(:field_10, I18n.t("#{ERROR_BASE_KEY}.startdate.outside_collection_window", year_combo: bulk_upload.year_combo, start_year: bulk_upload.year, end_year: bulk_upload.end_year), category: :setup)
    end
  end

  def validate_data_types
    unless attribute_set["field_11"].value_before_type_cast&.match?(/^\d+\.?0*$/)
      errors.add(:field_11, I18n.t("#{ERROR_BASE_KEY}.invalid_number", question: "rent type."))
    end
  end

  def validate_nulls
    field_mapping_for_errors.each do |error_key, fields|
      question_id = error_key.to_s
      question = questions.find { |q| q.id == question_id }

      next unless question
      next if log.optional_fields.include?(question.id)
      next if question.completed?(log)

      if setup_question?(question)
        fields.each do |field|
          if field.present? && errors.none? { |e| fields.include?(e.attribute) } && @before_errors.none? { |e| fields.include?(e.attribute) }
            errors.add(field, question.unanswered_error_message, category: :setup)
          end
        end
      else
        fields.each do |field|
          if errors.none? { |e| fields.include?(e.attribute) } && @before_errors.none? { |e| fields.include?(e.attribute) }
            errors.add(field, question.unanswered_error_message)
          end
        end
      end
    end
  end

  def validate_related_location_exists
    if scheme && field_6.present? && location.nil? && :field_6.present?
      block_log_creation!
      errors.add(:field_6, I18n.t("#{ERROR_BASE_KEY}.location.must_relate_to_org"), category: :setup)
    end
  end

  def validate_related_scheme_exists
    if field_5.present? && :field_5.present? && owning_organisation.present? && managing_organisation.present? && scheme.nil?
      block_log_creation!
      errors.add(:field_5, I18n.t("#{ERROR_BASE_KEY}.scheme.must_relate_to_org"), category: :setup)
    end
  end

  def validate_managing_org_related
    if owning_organisation && managing_organisation && !owning_organisation.can_be_managed_by?(organisation: managing_organisation)
      block_log_creation!

      if errors[:field_2].blank?
        errors.add(:field_2, I18n.t("#{ERROR_BASE_KEY}.managing_organisation.no_relationship"), category: :setup)
      end
    end
  end

  def validate_managing_org_exists
    if managing_organisation.nil?
      block_log_creation!

      if field_2.present? && errors[:field_2].blank?
        errors.add(:field_2, I18n.t("#{ERROR_BASE_KEY}.managing_organisation.not_found"), category: :setup)
      end
    end
  end

  def validate_managing_org_data_given
    if field_2.blank?
      block_log_creation!
      errors.add(:field_2, I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "managing organisation."), category: :setup)
    end
  end

  def validate_owning_org_owns_stock
    if owning_organisation && !owning_organisation.holds_own_stock?
      block_log_creation!

      if errors[:field_1].blank?
        errors.add(:field_1, I18n.t("#{ERROR_BASE_KEY}.owning_organisation.not_stock_owner"), category: :setup)
      end
    end
  end

  def validate_owning_org_exists
    if owning_organisation.nil?
      block_log_creation!

      if field_1.present? && errors[:field_1].blank?
        errors.add(:field_1, I18n.t("#{ERROR_BASE_KEY}.owning_organisation.not_found"), category: :setup)
      end
    end
  end

  def validate_owning_org_data_given
    if field_1.blank?
      block_log_creation!
      errors.add(:field_1, I18n.t("#{ERROR_BASE_KEY}.not_answered", question: "owning organisation."), category: :setup)
    end
  end

  def validate_owning_org_permitted
    return unless owning_organisation
    return if bulk_upload_organisation.affiliated_stock_owners.include?(owning_organisation)

    block_log_creation!

    return if errors[:field_1].present?

    if bulk_upload.user.support?
      errors.add(:field_1, I18n.t("#{ERROR_BASE_KEY}.owning_organisation.not_permitted.support", org_name: bulk_upload_organisation.name), category: :setup)
    else
      errors.add(:field_1, I18n.t("#{ERROR_BASE_KEY}.owning_organisation.not_permitted.not_support"), category: :setup)
    end
  end

  def validate_all_charges_given
    return if supported_housing? && field_142 == 1

    blank_charge_fields, other_charge_fields = {
      field_142: "basic rent",
      field_143: "service charge",
      field_144: "personal service charge",
      field_145: "support charge",
    }.partition { |field, _| public_send(field).blank? }.map(&:to_h)

    blank_charge_fields.each do |field, charge|
      errors.add(field, I18n.t("#{ERROR_BASE_KEY}.charges.missing_charges", sentence_fragment: charge))
    end

    # if there were any errors, add an error to all the remaining present charges to make this entire section invalid
    if blank_charge_fields.any?
      other_charge_fields.each_key do |field|
        errors.add(field, I18n.t("#{ERROR_BASE_KEY}.charges.related_to_missing_charge"))
      end
    end
  end

  def all_charges_given?
    field_142.present? && field_143.present? && field_144.present? && field_145.present?
  end

  def setup_question?(question)
    log.form.setup_sections[0].subsections[0].questions.include?(question)
  end

  def validate_if_log_already_exists
    if log_already_exists?
      error_message = I18n.t("#{ERROR_BASE_KEY}.duplicate")

      errors.add(:field_1, error_message) # owning_organisation
      errors.add(:field_8, error_message) # startdate
      errors.add(:field_9, error_message) # startdate
      errors.add(:field_10, error_message) # startdate
      errors.add(:field_13, error_message) # tenancycode
      errors.add(:field_18, error_message) # uprn
      errors.add(:field_19, error_message) # address_line_1
      errors.add(:field_23, error_message) # postcode_full
      errors.add(:field_24, error_message) # postcode_full
      errors.add(:field_25, error_message) # la
      errors.add(:field_41, error_message) # age1
      errors.add(:field_42, error_message) # sexrab1
      errors.add(:field_47, error_message) # ecstat1
      errors.add(:field_140, error_message) unless general_needs? # household_charge
      errors.add(:field_142, error_message) # brent
      errors.add(:field_143, error_message) # scharge
      errors.add(:field_144, error_message) # pscharge
      errors.add(:field_145, error_message) # chcharge
    end
  end

  def field_referral_register_la_valid?
    if owning_organisation&.la?
      [1, 2, 3, 4, 10].include?(field_131)
    else
      field_131.blank?
    end
  end

  def field_referral_register_prp_valid?
    if owning_organisation&.prp?
      [5, 6, 7, 8, 9].include?(field_132)
    else
      field_132.blank?
    end
  end

  def field_referral_noms_valid?
    case field_132
    when 6
      [1, 2, 3, 4].include?(field_133)
    when 7
      [5, 6, 7, 8].include?(field_133)
    else
      field_133.blank?
    end
  end

  def field_referral_org_la_valid?
    if owning_organisation&.la?
      case field_131
      when 3
        [21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31].include?(field_148)
      when 10
        [32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42].include?(field_148)
      else
        field_148.blank?
      end
    else
      field_148.blank?
    end
  end

  def field_referral_org_prp_valid?
    case field_133
    when 1
      [1, 2, 3, 4, 5, 6, 7, 8, 9, 10].include?(field_134)
    when 7
      [11, 12, 13, 14, 15, 16, 17, 18, 19, 20].include?(field_134)
    else
      field_134.blank?
    end
  end

  def referral_fields_valid?
    field_referral_register_la_valid? && field_referral_org_la_valid? && field_referral_register_prp_valid? && field_referral_noms_valid? && field_referral_org_prp_valid?
  end

  def validate_referral_fields
    return if renewal?
    return if referral_fields_valid?

    %i[field_131 field_132 field_133 field_134 field_148].each do |field|
      errors.add(field, I18n.t("#{ERROR_BASE_KEY}.referral.invalid_option"))
    end
  end

  def invalid_fields
    @invalid_fields ||= []
  end

  def add_errors_for_invalid_fields
    invalid_fields.each do |field|
      # ensure questions not routed to are not included in error report
      error_questions_ids = field_mapping_for_errors
                       .select { |_k, fields| fields.map(&:to_s).include?(field.to_s) }
                       .keys
                       .map(&:to_s)
      error_questions = questions.select { |question| error_questions_ids.include?(question.id) }
      next if error_questions.none? { |question| question.page.routed_to?(log, nil) }

      errors.delete(field) # take precedence over any other errors as this is a BU format issue
      errors.add(field, I18n.t("#{ERROR_BASE_KEY}.invalid_option", question: QUESTIONS[field.to_sym]))
    end
  end

  def field_mapping_for_errors
    {
      lettype: [:field_11],
      tenancycode: [:field_13],
      postcode_known: %i[field_23 field_24 field_25],
      postcode_full: %i[field_23 field_24 field_25],
      la: %i[field_25],
      owning_organisation: [:field_1],
      managing_organisation: [:field_2],
      owning_organisation_id: [:field_1],
      managing_organisation_id: [:field_2],
      renewal: [:field_7],
      scheme_id: (:field_5.present? ? [:field_5] : nil),
      scheme: (:field_5.present? ? [:field_5] : nil),
      location_id: (:field_6.present? ? [:field_6] : nil),
      location: (:field_6.present? ? [:field_6] : nil),
      assigned_to: [:field_3],
      needstype: [:field_4],
      rent_type: %i[field_11],
      startdate: %i[field_8 field_9 field_10],
      unittype_gn: %i[field_26],
      wchair: %i[field_27],
      beds: %i[field_28],
      joint: %i[field_36],
      startertenancy: %i[field_37],
      tenancy: %i[field_38],
      tenancyother: %i[field_39],
      tenancylength: %i[field_40],
      declaration: %i[field_15],

      age1_known: %i[field_41],
      age1: %i[field_41],
      age2_known: %i[field_48],
      age2: %i[field_48],
      age3_known: %i[field_54],
      age3: %i[field_54],
      age4_known: %i[field_60],
      age4: %i[field_60],
      age5_known: %i[field_66],
      age5: %i[field_66],
      age6_known: %i[field_72],
      age6: %i[field_72],
      age7_known: %i[field_78],
      age7: %i[field_78],
      age8_known: %i[field_84],
      age8: %i[field_84],

      sexrab1: %i[field_42],
      sexrab2: %i[field_50],
      sexrab3: %i[field_56],
      sexrab4: %i[field_62],
      sexrab5: %i[field_68],
      sexrab6: %i[field_74],
      sexrab7: %i[field_80],
      sexrab8: %i[field_86],

      ethnic_group: %i[field_45],
      ethnic: %i[field_45],
      nationality_all: %i[field_46],
      nationality_all_group: %i[field_46],

      relat2: %i[field_49],
      relat3: %i[field_55],
      relat4: %i[field_61],
      relat5: %i[field_67],
      relat6: %i[field_73],
      relat7: %i[field_79],
      relat8: %i[field_85],

      ecstat1: %i[field_47],
      ecstat2: %i[field_53],
      ecstat3: %i[field_59],
      ecstat4: %i[field_65],
      ecstat5: %i[field_71],
      ecstat6: %i[field_77],
      ecstat7: %i[field_83],
      ecstat8: %i[field_89],

      armedforces: %i[field_90],
      leftreg: %i[field_91],
      reservist: %i[field_92],
      preg_occ: %i[field_93],
      housingneeds: %i[field_93],

      illness: %i[field_100],

      layear: %i[field_111],
      waityear: %i[field_112],
      reason: %i[field_113],
      reasonother: %i[field_114],
      prevten: %i[field_115],
      homeless: %i[field_116],

      prevloc: %i[field_120],
      previous_la_known: %i[field_120],
      ppcodenk: %i[field_117],
      ppostcode_full: %i[field_118 field_119],

      reasonpref: %i[field_121],
      rp_homeless: %i[field_122],
      rp_insan_unsat: %i[field_123],
      rp_medwel: %i[field_124],
      rp_hardship: %i[field_125],
      rp_dontknow: %i[field_126],

      cbl: %i[field_127],
      cap: %i[field_128],
      chr: %i[field_129],
      accessible_register: %i[field_130],
      letting_allocation: %i[field_127 field_128 field_129 field_130],

      referral_register: %i[field_131 field_132],
      referral_noms: %i[field_133],
      referral_org: %i[field_134 field_148],

      net_income_known: %i[field_135],
      incfreq: %i[field_136],
      earnings: %i[field_137],
      hb: %i[field_138],
      benefits: %i[field_139],

      period: %i[field_141],
      brent: %i[field_142],
      scharge: %i[field_143],
      pscharge: %i[field_144],
      supcharg: %i[field_145],
      tcharge: %i[field_142 field_143 field_144 field_145],
      household_charge: %i[field_140],
      hbrentshortfall: %i[field_146],
      tshortfall: %i[field_147],

      unitletas: %i[field_17],
      rsnvac: %i[field_16],
      sheltered: %i[field_35],

      illness_type_1: %i[field_109],
      illness_type_2: %i[field_103],
      illness_type_3: %i[field_106],
      illness_type_4: %i[field_101],
      illness_type_5: %i[field_102],
      illness_type_6: %i[field_104],
      illness_type_7: %i[field_105],
      illness_type_8: %i[field_108],
      illness_type_9: %i[field_107],
      illness_type_10: %i[field_110],

      irproduct_other: %i[field_12],

      propcode: %i[field_14],

      majorrepairs: %i[field_32 field_33 field_34],
      mrcdate: %i[field_32 field_33 field_34],

      voiddate: %i[field_29 field_30 field_31],

      uprn: [:field_18],
      address_line1: [:field_19],
      address_line2: [:field_20],
      town_or_city: [:field_21],
      county: [:field_22],
      uprn_selection: [:field_19],

      gender_same_as_sex1: %i[field_43],
      gender_description1: %i[field_44],
      gender_same_as_sex2: %i[field_51],
      gender_description2: %i[field_52],
      gender_same_as_sex3: %i[field_57],
      gender_description3: %i[field_58],
      gender_same_as_sex4: %i[field_63],
      gender_description4: %i[field_64],
      gender_same_as_sex5: %i[field_69],
      gender_description5: %i[field_70],
      gender_same_as_sex6: %i[field_75],
      gender_description6: %i[field_76],
      gender_same_as_sex7: %i[field_81],
      gender_description7: %i[field_82],
      gender_same_as_sex8: %i[field_87],
      gender_description8: %i[field_88],

    }.compact
  end

  def attribute_set
    @attribute_set ||= instance_variable_get(:@attributes)
  end

  def questions
    @questions ||= log.form.subsections.flat_map { |ss| ss.applicable_questions(log) }
  end

  def attributes_for_log
    attributes = {}

    attributes["lettype"] = nil # should get this from rent_type
    attributes["tenancycode"] = field_13
    attributes["owning_organisation"] = owning_organisation
    attributes["managing_organisation"] = managing_organisation
    attributes["renewal"] = renewal
    attributes["scheme"] = scheme
    attributes["location"] = location
    attributes["assigned_to"] = assigned_to || (bulk_upload.user.support? ? nil : bulk_upload.user)
    attributes["created_by"] = bulk_upload.user
    attributes["needstype"] = field_4
    attributes["rent_type"] = RENT_TYPE_BU_MAPPING[field_11]
    attributes["startdate"] = startdate
    attributes["unittype_gn"] = field_26
    attributes["wchair"] = field_27
    attributes["beds"] = field_26 == 2 ? 1 : field_28
    attributes["joint"] = field_36
    attributes["startertenancy"] = field_37
    attributes["tenancy"] = field_38
    attributes["tenancyother"] = field_39
    attributes["tenancylength"] = field_40
    attributes["declaration"] = field_15

    attributes["age1_known"] = age1_known?
    attributes["age1"] = field_41 if attributes["age1_known"]&.zero? && field_41&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age2_known"] = age2_known?
    attributes["age2"] = field_48 if attributes["age2_known"]&.zero? && field_48&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age3_known"] = age3_known?
    attributes["age3"] = field_54 if attributes["age3_known"]&.zero? && field_54&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age4_known"] = age4_known?
    attributes["age4"] = field_60 if attributes["age4_known"]&.zero? && field_60&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age5_known"] = age5_known?
    attributes["age5"] = field_66 if attributes["age5_known"]&.zero? && field_66&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age6_known"] = age6_known?
    attributes["age6"] = field_72 if attributes["age6_known"]&.zero? && field_72&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age7_known"] = age7_known?
    attributes["age7"] = field_78 if attributes["age7_known"]&.zero? && field_78&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["age8_known"] = age8_known?
    attributes["age8"] = field_84 if attributes["age8_known"]&.zero? && field_84&.match(/\A\d{1,3}\z|\AR\z/)

    attributes["sexrab1"] = field_42
    attributes["sexrab2"] = field_50
    attributes["sexrab3"] = field_56
    attributes["sexrab4"] = field_62
    attributes["sexrab5"] = field_68
    attributes["sexrab6"] = field_74
    attributes["sexrab7"] = field_80
    attributes["sexrab8"] = field_86

    attributes["ethnic_group"] = ethnic_group_from_ethnic
    attributes["ethnic"] = field_45
    attributes["nationality_all"] = field_46 if field_46.present? && valid_nationality_options.include?(field_46.to_s)
    attributes["nationality_all_group"] = nationality_group(attributes["nationality_all"])

    attributes["relat2"] = relationship_from_input_value(field_49)
    attributes["relat3"] = relationship_from_input_value(field_55)
    attributes["relat4"] = relationship_from_input_value(field_61)
    attributes["relat5"] = relationship_from_input_value(field_67)
    attributes["relat6"] = relationship_from_input_value(field_73)
    attributes["relat7"] = relationship_from_input_value(field_79)
    attributes["relat8"] = relationship_from_input_value(field_85)

    attributes["ecstat1"] = field_47
    attributes["ecstat2"] = field_53
    attributes["ecstat3"] = field_59
    attributes["ecstat4"] = field_65
    attributes["ecstat5"] = field_71
    attributes["ecstat6"] = field_77
    attributes["ecstat7"] = field_83
    attributes["ecstat8"] = field_89

    attributes["details_known_2"] = details_known?(2)
    attributes["details_known_3"] = details_known?(3)
    attributes["details_known_4"] = details_known?(4)
    attributes["details_known_5"] = details_known?(5)
    attributes["details_known_6"] = details_known?(6)
    attributes["details_known_7"] = details_known?(7)
    attributes["details_known_8"] = details_known?(8)

    attributes["armedforces"] = field_90
    attributes["leftreg"] = leftreg
    attributes["reservist"] = field_92

    attributes["preg_occ"] = field_93

    attributes["housingneeds"] = housingneeds
    attributes["housingneeds_type"] = housingneeds_type
    attributes["housingneeds_other"] = housingneeds_other

    attributes["illness"] = field_100

    attributes["layear"] = field_111
    attributes["waityear"] = field_112
    attributes["reason"] = field_113
    attributes["reasonother"] = field_114 if reason_is_other?
    attributes["prevten"] = field_115
    attributes["homeless"] = field_116

    attributes["prevloc"] = prevloc
    attributes["previous_la_known"] = previous_la_known
    attributes["ppcodenk"] = ppcodenk
    attributes["ppostcode_full"] = ppostcode_full

    attributes["reasonpref"] = field_121
    attributes["rp_homeless"] = field_122 unless rp_dontknow_conflict?
    attributes["rp_insan_unsat"] = field_123 unless rp_dontknow_conflict?
    attributes["rp_medwel"] = field_124 unless rp_dontknow_conflict?
    attributes["rp_hardship"] = field_125 unless rp_dontknow_conflict?
    attributes["rp_dontknow"] = field_126 unless rp_dontknow_conflict?

    attributes["cbl"] = cbl
    attributes["chr"] = chr
    attributes["cap"] = cap
    attributes["accessible_register"] = accessible_register
    attributes["letting_allocation_unknown"] = letting_allocation_unknown

    attributes["referral_register"] = referral_register
    attributes["referral_noms"] = referral_noms
    attributes["referral_org"] = referral_org

    attributes["net_income_known"] = net_income_known
    attributes["earnings"] = earnings
    attributes["incfreq"] = field_136
    attributes["hb"] = field_138
    attributes["benefits"] = field_139

    attributes["period"] = field_141
    attributes["brent"] = field_142 if all_charges_given?
    attributes["scharge"] = field_143 if all_charges_given?
    attributes["pscharge"] = field_144 if all_charges_given?
    attributes["supcharg"] = field_145 if all_charges_given?
    attributes["household_charge"] = supported_housing? ? field_140 : nil
    attributes["hbrentshortfall"] = field_146
    attributes["tshortfall_known"] = tshortfall_known
    attributes["tshortfall"] = field_147

    attributes["hhmemb"] = hhmemb

    attributes["unitletas"] = field_17
    attributes["rsnvac"] = rsnvac
    attributes["sheltered"] = field_35

    attributes["illness_type_1"] = field_109
    attributes["illness_type_2"] = field_103
    attributes["illness_type_3"] = field_106
    attributes["illness_type_4"] = field_101
    attributes["illness_type_5"] = field_102
    attributes["illness_type_6"] = field_104
    attributes["illness_type_7"] = field_105
    attributes["illness_type_8"] = field_108
    attributes["illness_type_9"] = field_107
    attributes["illness_type_10"] = field_110

    attributes["irproduct_other"] = field_12 if RENT_TYPE_BU_MAPPING[field_11] == 5

    attributes["propcode"] = field_14

    attributes["majorrepairs"] = majorrepairs

    attributes["mrcdate"] = mrcdate

    attributes["voiddate"] = voiddate

    attributes["first_time_property_let_as_social_housing"] = first_time_property_let_as_social_housing

    unless scheme_has_confidential_information?
      attributes["uprn_known"] = field_18.present? ? 1 : 0
      attributes["uprn_confirmed"] = 1 if field_18.present?
      attributes["skip_update_uprn_confirmed"] = true
      attributes["uprn"] = field_18
      attributes["address_line1"] = field_19
      attributes["address_line1_as_entered"] = field_19
      attributes["address_line2"] = field_20
      attributes["address_line2_as_entered"] = field_20
      attributes["town_or_city"] = field_21
      attributes["town_or_city_as_entered"] = field_21
      attributes["county"] = field_22
      attributes["county_as_entered"] = field_22
      attributes["postcode_full"] = postcode_full
      attributes["postcode_full_as_entered"] = postcode_full
      attributes["postcode_known"] = postcode_known
      attributes["la"] = field_25
      attributes["la_as_entered"] = field_25
      attributes["address_line1_input"] = address_line1_input
      attributes["postcode_full_input"] = postcode_full
      attributes["select_best_address_match"] = true if field_18.blank?
    end

    attributes["gender_same_as_sex1"] = field_43
    attributes["gender_description1"] = field_44
    attributes["gender_same_as_sex2"] = field_51
    attributes["gender_description2"] = field_52
    attributes["gender_same_as_sex3"] = field_57
    attributes["gender_description3"] = field_58
    attributes["gender_same_as_sex4"] = field_63
    attributes["gender_description4"] = field_64
    attributes["gender_same_as_sex5"] = field_69
    attributes["gender_description5"] = field_70
    attributes["gender_same_as_sex6"] = field_75
    attributes["gender_description6"] = field_76
    attributes["gender_same_as_sex7"] = field_81
    attributes["gender_description7"] = field_82
    attributes["gender_same_as_sex8"] = field_87
    attributes["gender_description8"] = field_88

    attributes
  end

  def address_line1_input
    [field_19, field_20, field_21].compact.join(", ")
  end

  def postcode_known
    if postcode_full.present?
      1
    elsif field_25.present?
      0
    end
  end

  def postcode_full
    [field_23, field_24].compact_blank.join(" ") if field_23 || field_24
  end

  def owning_organisation
    Organisation.find_by_id_on_multiple_fields(field_1)
  end

  def managing_organisation
    Organisation.find_by_id_on_multiple_fields(field_2)
  end

  def renewal
    case field_7
    when 1
      1
    when 2
      0
    else
      field_7
    end
  end

  def rsnvac
    field_16
  end

  def scheme
    return if field_5.nil? || owning_organisation.nil? || managing_organisation.nil?

    @scheme ||= Scheme.where(id: (owning_organisation.owned_schemes + managing_organisation.owned_schemes).map(&:id)).find_by_id_on_multiple_fields(field_5.strip, field_6)
  end

  def scheme_has_confidential_information?
    !!scheme&.has_confidential_information?
  end

  def location
    return if scheme.nil?

    @location ||= scheme.locations.find_by_id_on_multiple_fields(field_6)
  end

  def startdate
    year = field_10.to_s.strip.length.between?(1, 2) ? field_10 + 2000 : field_10
    Date.new(year, field_9, field_8) if field_10.present? && field_9.present? && field_8.present?
  rescue Date::Error
    Date.new
  end

  def ethnic_group_from_ethnic
    return nil if field_45.blank?

    case field_45
    when 1, 2, 3, 18, 20
      0
    when 4, 5, 6, 7
      1
    when 8, 9, 10, 11, 15
      2
    when 12, 13, 14
      3
    when 16, 19
      4
    when 17
      17
    end
  end

  def age1_known?
    return 1 if field_41 == "R"

    0
  end

  [
    { person: 2, field: :field_48 },
    { person: 3, field: :field_54 },
    { person: 4, field: :field_60 },
    { person: 5, field: :field_66 },
    { person: 6, field: :field_72 },
    { person: 7, field: :field_78 },
    { person: 8, field: :field_84 },
  ].each do |hash|
    define_method("age#{hash[:person]}_known?") do
      return 1 if public_send(hash[:field]) == "R"

      0 if send("person_#{hash[:person]}_present?")
    end
  end

  def details_known?(person_n)
    send("person_#{person_n}_present?") ? 0 : 1
  end

  def person_2_present?
    field_49.present? || field_48.present? || field_50.present? || field_51.present? || field_52.present?
  end

  def person_3_present?
    field_55.present? || field_54.present? || field_56.present? || field_57.present? || field_58.present?
  end

  def person_4_present?
    field_61.present? || field_60.present? || field_62.present? || field_63.present? || field_64.present?
  end

  def person_5_present?
    field_67.present? || field_66.present? || field_68.present? || field_69.present? || field_70.present?
  end

  def person_6_present?
    field_73.present? || field_72.present? || field_74.present? || field_75.present? || field_76.present?
  end

  def person_7_present?
    field_79.present? || field_78.present? || field_80.present? || field_81.present? || field_82.present?
  end

  def person_8_present?
    field_85.present? || field_84.present? || field_86.present? || field_87.present? || field_88.present?
  end

  def leftreg
    field_91
  end

  def housingneeds
    if field_98 == 1
      2
    elsif field_99 == 1
      3
    elsif field_98.blank? || field_98&.zero?
      1
    end
  end

  def housingneeds_type
    if field_94 == 1
      0
    elsif field_95 == 1
      1
    elsif field_96 == 1
      2
    else
      3
    end
  end

  def housingneeds_other
    return 1 if field_97 == 1

    0 if [field_94, field_95, field_96].include?(1)
  end

  def prevloc
    field_120
  end

  def previous_la_known
    prevloc.present? ? 1 : 0
  end

  def ppcodenk
    case field_117
    when 1
      0
    when 2
      1
    end
  end

  def ppostcode_full
    "#{field_118} #{field_119}".strip.gsub(/\s+/, " ")
  end

  def cbl
    case field_127
    when 2
      0
    when 1
      1
    end
  end

  def cap
    case field_128
    when 2
      0
    when 1
      1
    end
  end

  def chr
    case field_129
    when 2
      0
    when 1
      1
    end
  end

  def accessible_register
    case field_130
    when 2
      0
    when 1
      1
    end
  end

  def letting_allocation_unknown
    [cbl, chr, cap, accessible_register].all?(0) ? 1 : 0
  end

  def net_income_known
    case field_135
    when 1
      0
    when 2
      1
    when 3
      2
    end
  end

  def earnings
    field_137.presence&.round
  end

  def tshortfall_known
    field_146 == 1 ? 0 : 1
  end

  def hhmemb
    [
      person_2_present?,
      person_3_present?,
      person_4_present?,
      person_5_present?,
      person_6_present?,
      person_7_present?,
      person_8_present?,
    ].count(true) + 1
  end

  def majorrepairs
    mrcdate.present? ? 1 : 0
  end

  def mrcdate
    year = field_34.to_s.strip.length.between?(1, 2) ? field_34 + 2000 : field_34
    Date.new(year, field_33, field_32) if field_34.present? && field_33.present? && field_32.present?
  rescue Date::Error
    Date.new
  end

  def voiddate
    year = field_31.to_s.strip.length.between?(1, 2) ? field_31 + 2000 : field_31
    Date.new(year, field_30, field_29) if field_31.present? && field_30.present? && field_29.present?
  rescue Date::Error
    Date.new
  end

  def first_time_property_let_as_social_housing
    case rsnvac
    when 15, 16, 17
      1
    else
      0
    end
  end

  def valid_nationality_options
    %w[0] + GlobalConstants::COUNTRIES_ANSWER_OPTIONS.keys # 0 is "Prefers not to say"
  end

  def nationality_group(nationality_value)
    return unless nationality_value
    return 0 if nationality_value.zero?
    return 826 if nationality_value == 826

    12
  end

  def reason_is_other?
    field_113 == 20
  end

  def bulk_upload_organisation
    Organisation.find(bulk_upload.organisation_id)
  end

  def relationship_from_input_value(value)
    case value
    when 1
      "P" # yes
    when 2
      "X" # no
    when 3
      "R" # refused
    end
  end

  def rp_dontknow_conflict?
    other_reason_fields = %i[field_122 field_123 field_124 field_125]
    if field_121 == 1
      selected_reasons = other_reason_fields.select { |field| send(field) == 1 }
      dont_know_selected = field_126 == 1

      return true if selected_reasons.any? && dont_know_selected
    end
    false
  end

  def referral_register
    return unless owning_organisation
    # by default CORE will ingest all these fields and nil questions that aren't asked.
    # here, we specifically want the log to be invalid if any of the referral fields are wrong.
    # BU will only consider a log invalid if its incomplete.
    # so, nil these fields if any are invalid.
    return unless referral_fields_valid?

    if owning_organisation.la?
      field_131
    else
      field_132
    end
  end

  def referral_noms
    return unless owning_organisation
    return unless referral_fields_valid?

    if owning_organisation.prp?
      field_133
    end
  end

  def referral_org
    return unless owning_organisation
    return unless referral_fields_valid?

    if owning_organisation.la?
      field_148
    else
      field_134
    end
  end
end
