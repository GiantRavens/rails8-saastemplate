class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable, :confirmable, :lockable

  has_one_attached :avatar
  has_many :media_objects, dependent: :destroy

  # Virtual attribute used by admin/users form to remove the avatar
  attr_accessor :remove_avatar

  def full_name
    [ firstname, middlename, (nickname.present? ? "\"#{nickname}\"" : nil), lastname ].compact.reject(&:blank?).join(" ")
  end

  def account_status
    if locked_at.present?
      "Locked"
    elsif confirmed_at.nil?
      "Pending Confirmation"
    else
      "Active"
    end
  end

  # Extract normalized organization domain from email. Collapses subdomains.
  def org_domain
    return nil if email.blank?
    host = email.split("@").last.to_s.downcase
    # Collapse common subdomains like sub.example.org -> example.org
    parts = host.split(".")
    return host if parts.length <= 2
    parts.last(2).join(".")
  end
end
