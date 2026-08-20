# frozen_string_literal: true

# name: discourse-no-user-id
# about: Exposes a Nintendo-Online user ID from DiscourseConnect on topic posts.
# version: 1.0.0
# authors: Nintendo-Online

after_initialize do
  plugin = self

  TopicView.on_preload do |topic_view|
    next unless plugin.enabled?

    users = topic_view.posts.filter_map(&:user).uniq
    next if users.empty?

    ActiveRecord::Associations::Preloader.new(
      records: users,
      associations: :single_sign_on_record,
    ).call
  end

  add_to_serializer(:post, :no_user_id) do
    plugin.enabled? ? object.user&.single_sign_on_record&.external_id : nil
  end
end
