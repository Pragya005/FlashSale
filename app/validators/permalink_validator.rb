# app/validators/permalink_validator.rb
class PermalinkValidator < ActiveModel::EachValidator
  MIN_WORDS = 3

  def validate_each(record, attribute, value)
    value = value.to_s

    if value.blank?
      record.errors.add(attribute, "can't be blank")
      return
    end

    if value.match?(/[A-Z]/)
      record.errors.add(attribute, 'must not contain uppercase letters')
    end

    if value.match?(/[^A-Za-z0-9-]/)
      record.errors.add(attribute, 'must not contain spaces, underscores or special characters')
    end

    if value.start_with?('-') || value.end_with?('-')
      record.errors.add(attribute, 'must not start or end with a hyphen')
    end

    if value.include?('--')
      record.errors.add(attribute, 'must not contain consecutive hyphens')
    end

    if value.split('-').size < MIN_WORDS
      record.errors.add(attribute, "must have at least #{MIN_WORDS} words separated by hyphens")
    end
  end
end
