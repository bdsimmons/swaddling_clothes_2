class ReportsController < ApplicationController
  before_action :require_admin

  def index
    @start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : Date.current.beginning_of_month
    @end_date = params[:end_date].present? ? Date.parse(params[:end_date]) : Date.current

    # Base scope for date range (unscoped to remove default ordering for aggregations)
    visits_scope = Visit.unscoped.where(date: @start_date..@end_date)

    # For displaying visits list (with eager loading, ordering added back)
    @visits = visits_scope.includes(:client, :user, visit_items: :item).order(date: :desc)

    # Summary stats
    @total_visits = visits_scope.count
    @unique_clients = visits_scope.distinct.count(:client_id)
    @total_items = visits_scope.joins(:visit_items).sum("visit_items.amount")

    # Items breakdown
    @items_by_category = Category.joins(items: { visit_items: :visit })
      .where(visits: { date: @start_date..@end_date })
      .group("categories.name", "items.name")
      .sum("visit_items.amount")
      .group_by { |(category, _item), _count| category }
      .transform_values { |items| items.map { |(_, item), count| [item, count] }.to_h }

    # Visits by employee
    @visits_by_employee = visits_scope.left_joins(:user).group("COALESCE(users.name, 'Unassigned')").count

    # Visits by day of week
    @visits_by_day = visits_scope.group("EXTRACT(DOW FROM date)").count
      .transform_keys { |dow| Date::DAYNAMES[dow.to_i] }
  end

  private

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "You must be an admin to access reports."
    end
  end
end
