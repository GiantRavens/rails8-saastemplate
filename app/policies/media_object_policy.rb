class MediaObjectPolicy < ApplicationPolicy
  class Scope < Scope
    DISALLOWED = %w[gmail.com yahoo.com outlook.com hotmail.com icloud.com].freeze

    def resolve
      return scope.all if user&.is_appadmin?
      return scope.where(user_id: user.id) unless user&.is_orgadmin?

      # Org admin: own + same org domain (unless disallowed)
      org_domain = user.org_domain
      return scope.where(user_id: user.id) if org_domain.blank? || DISALLOWED.include?(org_domain)

      scope.joins(:user).where("users.email LIKE ? OR users.id = ?", "%@#{org_domain}", user.id)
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
    record.user_id == user.id || (user&.is_orgadmin? && same_org?(record.user))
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
