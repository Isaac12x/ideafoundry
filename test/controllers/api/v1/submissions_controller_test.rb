require "test_helper"

class Api::V1::SubmissionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @api_key = ApiKey.generate(user: @user, name: "Openclaw Gateway")
    @auth_headers = { "Authorization" => "Bearer #{@api_key.raw_token}" }
  end

  test "creates a submission and returns a temporary idea id" do
    assert_difference "Submission.count", 1 do
      post api_v1_submissions_url,
           params: {
             title: "Gateway idea",
             body: "Initial gateway note",
             source: "openclaw_gateway"
           }.to_json,
           headers: @auth_headers.merge("Content-Type" => "application/json")
    end

    assert_response :created

    json = JSON.parse(response.body)

    assert_equal "created", json["action"]
    assert_equal "submission", json["target"]
    assert_match(/\AIDEA-TMP-\d{8}-[A-Z0-9]{4}\z/, json["temporary_idea_id"])
  end

  test "notifies the user and stores capture context for a new API submission" do
    capture_context = { url: "https://example.com/article", page_title: "Article", captured_at: "2026-11-28T12:00:00+00:00" }

    assert_difference "@user.notifications.count", 1 do
      post api_v1_submissions_url,
           params: { title: "Captured idea", body: "A note", source: "chrome-extension", source_reference: "capture-123", capture_context: capture_context }.to_json,
           headers: @auth_headers.merge("Content-Type" => "application/json")
    end

    assert_response :created
    submission = Submission.find_by!(source: "chrome-extension", source_reference: "capture-123")
    notification = @user.notifications.order(:id).last

    assert_equal "New intake: Captured idea", notification.title
    assert_equal submission_path(submission), notification.url
    assert_equal "https://example.com/article", submission.raw_data.dig("events", 0, "payload", "capture_context", "url")
  end

  test "does not notify when an API submission is appended" do
    submission = IntakeSubmissionService.new(user: @user, title: "Captured idea", body: "A note", source: "chrome-extension").call.submission

    assert_no_difference "@user.notifications.count" do
      post api_v1_submissions_url,
           params: { temporary_idea_id: submission.temporary_idea_id, body: "Follow-up", source: "chrome-extension" }.to_json,
           headers: @auth_headers.merge("Content-Type" => "application/json")
    end

    assert_response :success
  end

  test "rolls back the submission and its attachment if notification creation fails" do
    request = {
      title: "Captured idea",
      body: "A note",
      source: "chrome-extension",
      files: [ { filename: "note.txt", content_type: "text/plain", data: Base64.strict_encode64("attachment") } ]
    }.to_json

    assert_no_difference [ "Submission.count", "ActiveStorage::Attachment.count", "ActiveStorage::Blob.count", "Notification.count" ] do
      Notification.stub(:notify!, ->(*) { raise "notification failed" }) do
        assert_raises(RuntimeError) do
          post api_v1_submissions_url, params: request, headers: @auth_headers.merge("Content-Type" => "application/json")
        end
      end
    end
  end

  test "returns conflict when an API source reference is repeated" do
    params = { title: "Captured idea", body: "A note", source: "chrome-extension", source_reference: "capture-123" }.to_json
    headers = @auth_headers.merge("Content-Type" => "application/json")
    post api_v1_submissions_url, params: params, headers: headers

    assert_response :created
    assert_no_difference "Submission.count" do
      post api_v1_submissions_url, params: params, headers: headers
    end

    assert_response :conflict
  end

  test "appends to an existing submission via temporary idea id and can fetch it by that id" do
    post api_v1_submissions_url,
         params: {
           title: "Gateway idea",
           body: "Initial gateway note",
           source: "openclaw_gateway"
         }.to_json,
         headers: @auth_headers.merge("Content-Type" => "application/json")

    temporary_idea_id = JSON.parse(response.body)["temporary_idea_id"]

    assert_no_difference "Submission.count" do
      post api_v1_submissions_url,
           params: {
             temporary_idea_id: temporary_idea_id,
             body: "Follow-up note from chat",
             source: "openclaw_gateway"
           }.to_json,
           headers: @auth_headers.merge("Content-Type" => "application/json")
    end

    assert_response :success

    submission = Submission.find_by_reference!(temporary_idea_id)
    assert_includes submission.body, "Follow-up note from chat"

    get api_v1_submission_url(temporary_idea_id), headers: @auth_headers

    assert_response :success

    json = JSON.parse(response.body)
    assert_equal temporary_idea_id, json["temporary_idea_id"]
    assert_equal submission.id, json["id"]
  end
end
