class MediaObjectPolicy < ApplicationPolicy
  class Scope < Scope
    DISALLOWED = %w[gmail.com yahoo.com outlook.com hotmail.com icloud.com].freeze

    def resolve
      return scope.all if user&.is_appadmin?
      # Regular users: only their own
      return scope.where(user_id: user.id) unless user&.is_orgadmin?

      # Org admin: own + same org domain and not private (unless owner)
      org_domain = user.org_domain
      return scope.where(user_id: user.id) if org_domain.blank? || DISALLOWED.include?(org_domain)

      # Same-domain non-private OR own
      scope.joins(:user)
           .where("users.id = :uid OR (users.email LIKE :domain AND (media_objects.is_private = FALSE OR media_objects.is_private IS NULL))",
                  uid: user.id, domain: "%@#{org_domain}")
    end
  end

  def index?
    user.present?
  end

  def create?
    user.present?
  end

  def destroy?
    return true if user&.is_appadmin?
    record.user_id == user.id || (user&.is_orgadmin? && same_org?(record.user))
  end

  def use_as_avatar?
    return true if user&.is_appadmin?
    record.user_id == user.id
  end

  def show?
    return true if user&.is_appadmin?
    return true if record.user_id == user.id
    return false if record.is_private?
    user&.is_orgadmin? && same_org?(record.user)
  end

  def rebuild_thumbnails?
    user&.is_appadmin?
  end

  private

  def same_org?(other_user)
    return false if other_user.nil?
    u1 = user.org_domain
    u2 = other_user.org_domain
    u1.present? && u1 == u2 && !Scope::DISALLOWED.include?(u1)
  end
end
