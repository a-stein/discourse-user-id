# frozen_string_literal: true

RSpec.describe PostSerializer do
  let(:topic) { Fabricate(:topic) }
  let(:sso_user) { Fabricate(:user) }
  let(:plain_user) { Fabricate(:user) }
  let!(:sso_record) do
    Fabricate(:single_sign_on_record, user: sso_user, external_id: "43")
  end
  let(:sso_post) { Fabricate(:post, topic: topic, user: sso_user) }
  let(:plain_post) { Fabricate(:post, topic: topic, user: plain_user) }

  it "serializes the DiscourseConnect external ID as no_user_id" do
    expect(described_class.new(sso_post, scope: Guardian.new, root: false).as_json[:no_user_id]).to eq("43")
  end

  it "serializes nil when the post author has no DiscourseConnect record" do
    expect(described_class.new(plain_post, scope: Guardian.new, root: false).as_json).to include(no_user_id: nil)
  end

  it "preloads SSO records once for the topic view instead of querying per post" do
    sso_post
    plain_post

    topic_view = TopicView.new(topic, nil)
    expect(topic_view.posts.map { |post| post.user.association(:single_sign_on_record).loaded? }).to all(eq(true))

    queries =
      track_sql_queries do
        topic_view.posts.each do |post|
          described_class.new(post, scope: Guardian.new, root: false).as_json[:no_user_id]
        end
      end

    expect(queries.grep(/FROM "single_sign_on_records"/)).to be_empty
  end
end
