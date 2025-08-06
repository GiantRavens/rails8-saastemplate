class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable, :trackable, :confirmable, :lockable

  has_one_attached :avatar

  def full_name
    [firstname, middlename, (nickname.present? ? "\"#{nickname}\"" : nil), lastname].compact.reject(&:blank?).join(" ")
  end

  def account_status
    if locked_at.present?
      'Locked'
    elsif confirmed_at.nil?
      'Pending Confirmation'
    else
      'Active'
    end
  end
end
