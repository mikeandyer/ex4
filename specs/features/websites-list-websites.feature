Feature: List Websites
  As a user
  I want to view all my websites
  So that I can see their names and statuses

  # ========== Preconditions ==========

  Rule: Precondition (State) - User must be authenticated
    Example: Unauthenticated user cannot list websites
      When unauthenticated user queries their website list
      Then the operation fails
      And error message should be "authentication required"

  # ========== Postconditions ==========

  Rule: Postcondition (Response) - All user's websites with status should be returned
    Example: User with multiple websites sees all of them
      Given user "Alice" authenticates successfully
      And user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      And user "Alice" creates website "My Store"
      When user "Alice" queries their website list
      Then the operation succeeds
      And query result should contain:
        | name     | status       |
        | My Blog  | ACTIVE       |
        | My Store | PROVISIONING |

    Example: User with no websites sees empty list
      Given user "Alice" authenticates successfully
      When user "Alice" queries their website list
      Then the operation succeeds
      And query result should be empty
