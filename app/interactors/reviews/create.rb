module Reviews
  class Create
    include Interactor

    delegate :user, :attributes, to: :context

    def call
      ActiveRecord::Base.transaction do
        context.review = user.reviews.create!(attributes)
      end
    rescue ActiveRecord::RecordInvalid => e
      context.fail!(errors: e.record.errors)
    end
  end
end
