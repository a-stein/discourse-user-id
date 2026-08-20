# discourse-no-user-id

This Discourse plugin adds `no_user_id` to every serialized topic post. The value is read only from `User#single_sign_on_record#external_id`.

## Installation

1. Publish this directory as its own Git repository.
2. Add its Git URL in the Discourse container configuration under `hooks.after_code` with `git clone` into `plugins/discourse-no-user-id`.
3. Rebuild Discourse with `./launcher rebuild app`.

## Behaviour and performance

- A linked user receives `"no_user_id": "43"`; a user without a DiscourseConnect record receives `"no_user_id": null`.
- `TopicView.on_preload` batches `single_sign_on_record` for all users in the loaded post batch. Serializing the posts therefore adds no per-post SSO query.
- The plugin makes no request to Nintendo-Online, stores no mapping, and does not match usernames.

## Verification

```ruby
user = User.find_by(username: "Alex")
user.single_sign_on_record&.external_id
```

Then inspect a topic in the browser:

```js
fetch(location.pathname + ".json")
  .then((response) => response.json())
  .then((topic) => console.table(topic.post_stream.posts.map((post) => ({
    username: post.username,
    user_id: post.user_id,
    no_user_id: post.no_user_id,
  }))));
```

Run the plugin spec from a Discourse checkout with `bundle exec rspec plugins/discourse-no-user-id/spec`.
