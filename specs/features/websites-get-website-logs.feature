Feature: Get Website Logs
  As a user
  I want to view logs for my website
  So that I can troubleshoot issues and monitor deployment/runtime activity

  Background:
    Given user "Alice" authenticates successfully

  # ========== Preconditions ==========

  Rule: Precondition (State) - User must be authenticated
    Example: Unauthenticated user cannot view logs
      Given user "Alice" creates website "My Blog"
      When unauthenticated user queries logs for website "My Blog"
      Then the operation fails
      And error message should be "authentication required"

  Rule: Precondition (State) - User must own the website
    Example: Cannot view another user's website logs
      Given user "Bob" authenticates successfully
      And user "Bob" creates website "Bob's Site"
      When user "Alice" queries logs for website "Bob's Site"
      Then the operation fails
      And error message should be "forbidden"

  Rule: Precondition (Parameter) - Website ID is required
    Example: Cannot query logs without website ID
      When user "Alice" queries logs without websiteId
      Then the operation fails
      And error message should be "websiteId is required"

  # ========== Postconditions ==========

  Rule: Postcondition (Response) - All logs should be returned by default
    Example: User views all logs for active website
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      When user "Alice" queries logs for website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field | description                         |
        | logs  | chronologically ordered log entries |
        | total | total number of log entries         |

  Rule: Postcondition (Response) - Logs should support filtering by type
    Example: User views only deployment logs
      Given user "Alice" creates website "My Blog"
      And event: deployment started for website "My Blog"
      And event: deployment step 1 completed for website "My Blog"
      And event: deployment step 2 completed for website "My Blog"
      When user "Alice" queries logs for website "My Blog" with type "deployment"
      Then the operation succeeds
      And query result should contain:
        | field | description            |
        | logs  | deployment log entries |
      And each log entry should contain:
        | field     | description                   |
        | step      | deployment step number        |
        | status    | completed, failed, or running |
        | message   | step description              |
        | timestamp | when step occurred            |

    Example: User views only runtime logs
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      When user "Alice" queries logs for website "My Blog" with type "runtime"
      Then the operation succeeds
      And query result should contain:
        | field | description                   |
        | logs  | runtime log entries from pods |

  Rule: Postcondition (Response) - Logs should support pagination
    Example: User retrieves logs with pagination
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      When user "Alice" queries logs for website "My Blog" with limit 50 and offset 0
      Then the operation succeeds
      And query result should contain:
        | field  | description               |
        | logs   | up to 50 log entries      |
        | total  | total available log count |
        | limit  | 50                        |
        | offset | 0                         |
