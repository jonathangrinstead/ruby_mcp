# frozen_string_literal: true

module RubyMCP
  class TaskExecuteJob < ActiveJob::Base
    queue_as :default

    def perform(task_id)
      task = Task.find_by(id: task_id)
      if task&.claim!
        context = task.restored_context
        tool = task.authorised_tool(context: context)
        raise Tool::Error, 'Task is no longer authorised' unless tool

        arguments = task.arguments.deep_symbolize_keys
        tool.input_schema.validate_arguments(arguments)
        response = Tool.response(tool.new(context: context, task: task).call(**arguments))
        task.finish!(status: response.error? ? 'failed' : 'completed', result: response.to_h)
      end
    rescue Task::Cancelled
      task.cancel!
    rescue StandardError => exception
      Rails.error.report(exception)
      task&.finish!(status: 'failed', message: exception.is_a?(Tool::Error) ? exception.message : 'Background task failed')
    end
  end
end
