class StrongPasswordValidator < ActiveModel::EachValidator
  MIN_LENGTH = 8

  def validate_each(record, attribute, value)
    if value.blank?
      record.errors.add(attribute, "can't be blank")
      return
    end

    if value.length < MIN_LENGTH
      record.errors.add(attribute, "must be at least #{MIN_LENGTH} characters")
    end

    record.errors.add(attribute, "must include a lowercase letter") unless value.match?(/[a-z]/)
    record.errors.add(attribute, "must include an uppercase letter") unless value.match?(/[A-Z]/)
    record.errors.add(attribute, "must include a number")            unless value.match?(/\d/)
    record.errors.add(attribute, "must include a special character") unless value.match?(/[^A-Za-z0-9]/)
    record.errors.add(attribute, "can't contain spaces")             if value.match?(/\s/)
  end 
end