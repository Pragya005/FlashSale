class StrongPasswordValidator < ActiveModel::EachValidator
  MIN_LENGTH = 8
  LOWERCASE_LETTERS = /[a-z]/
  UPPERCASE_LETTERS = /[A-Z]/
  NUMBERS_REGEX = /\d/
  SPECIAL_CHARACTERS = /[^A-Za-z0-9]/
  BLANK_SPACES = /\s/

  def validate_each(record, attribute, value)
    if value.blank?
      record.errors.add(attribute, "can't be blank")
      return
    end

    if value.length < MIN_LENGTH
      record.errors.add(attribute, "must be at least #{MIN_LENGTH} characters")
    end

    record.errors.add(attribute, 'must include a lowercase letter') unless value.match?(LOWERCASE_LETTERS)
    record.errors.add(attribute, 'must include an uppercase letter') unless value.match?(UPPERCASE_LETTERS)
    record.errors.add(attribute, 'must include a number')            unless value.match?(NUMBERS_REGEX)
    record.errors.add(attribute, 'must include a special character') unless value.match?(SPECIAL_CHARACTERS)
    record.errors.add(attribute, "can't contain spaces")             if value.match?(BLANK_SPACES)
  end
end
