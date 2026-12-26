# app/validators/permalink_validator.rb
class PermalinkValidator < ActiveModel::EachValidator
  FORMAT = /\A[A-Za-z0-9]+(?:-[A-Za-z0-9]+){2,}\z/.freeze

  def validate_each(record, attribute, value)
    unless value.to_s.match?(FORMAT)
      record.errors.add(attribute, 'can only contain lowercase letters, numbers and single hyphens')
    end
  end
end
