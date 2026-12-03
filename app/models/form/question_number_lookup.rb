module Form::QuestionNumberLookup
  # every year currently visible should have an explicit question number specified.
  # however, form_handler.rb will still initialise the next form even if its not visible.
  # so we have a fallback to the latest year for these future years so all question have a question number.
  #
  # some hashes are complex and require a second key to find the correct year.
  # 2025 and before the question number used to depend on the ownershipsch and other log attributes
  # 2026 and beyond we use the subsection ID for consistency
  def get_question_number_from_hash(hash, value_key: nil)
    year = if hash[form.start_date.year].present?
             form.start_date.year
           else
             hash.keys.max
           end

    hash_value = hash[year]

    return hash_value if hash_value.is_a?(Integer)

    hash_value[value_key]
  end
end
