.review as $r | {
  pr: .pull_request.number, review: .review.id, head: .review.commit_id,
  reviewer: .review.user.login, summary: .review.body,
  comments: [$threads[0][][] |
    select(.pull_request_review_id == $r.id and .user.login == $r.user.login) |
    {id,path,line: (.line // .original_line),side,body,diff_hunk,original_commit_id}]
}
