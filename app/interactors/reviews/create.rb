module Reviews
  class Create
    include Interactor

    delegate :user, :attributes, to: :context

    def call
      ActiveRecord::Base.transaction do
        context.review = user.reviews.create!(attributes)
      end
    end
  end
end
