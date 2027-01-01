# frozen_string_literal: true

module RubyMCP
  module Component
    extend ActiveSupport::Concern

    included do
      extend ActiveSupport::DescendantsTracker
      attr_reader :context
    end

    class_methods do
      def abstract!
        @abstract = true
      end

      def abstract?
        @abstract == true
      end

      def visible?(context:)
        true
      end

      def available?(context:)
        self.name.present? && !self.abstract? && self.visible?(context: context)
      end

      def available(context:)
        self.descendants.select { |component| component.available?(context: context) }.sort_by(&:name_value)
      end

      def name_value
        @name_value ||= self.name&.delete_suffix(self::NAME_SUFFIX)&.underscore&.tr('/', '_')
      end
    end

    def initialize(context: {})
      @context = context
    end

    def current_account
      self.context.fetch(:current_account)
    end
  end
end
