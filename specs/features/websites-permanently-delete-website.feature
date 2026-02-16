Feature: Permanently Delete Website
  As a user
  I want to permanently delete my website
  So that all hosting resources are removed

  Background:
    Given user "Alice" authenticates successfully

  # ========== Preconditions ==========

  Rule: Precondition (State) - User must be authenticated
    Example: Unauthenticated user cannot delete website
      Given user "Alice" creates website "My Blog"
      When unauthenticated user permanently deletes website "My Blog"
      Then the operation fails
      And error message should be "authentication required"

  Rule: Precondition (State) - User must own the website
    Example: Cannot delete website user doesn't own
      Given user "Bob" authenticates successfully
      And user "Bob" creates website "Bob's Store"
      When user "Alice" permanently deletes website "Bob's Store"
      Then the operation fails
      And error message should be "forbidden"

  Rule: Precondition (State) - Website must exist
    Example: Cannot delete non-existent website
      When user "Alice" permanently deletes website with id "non-existent-id"
      Then the operation fails
      And error message should be "not found"

  Rule: Precondition (Parameter) - Website ID is required
    Example: Cannot delete website without ID
      When user "Alice" permanently deletes website without id
      Then the operation fails
      And error message should be "websiteId is required"

  # ========== Postconditions ==========

  Rule: Postcondition (State) - Website and all hosting resources should be removed
    Example: User permanently deletes active website
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      When user "Alice" permanently deletes website "My Blog"
      Then the operation succeeds
      And website "My Blog" should not exist
      And all hosting resources for "My Blog" should be removed
      And WebsitePermanentlyDeleted event should be triggered with:
        | field     | description        |
        | websiteId | My Blog's id       |
        | userId    | Alice's user id    |
        | deletedAt | deletion timestamp |

    Example: User permanently deletes website during deployment
      Given user "Alice" creates website "My Store"
      And event: deployment started for website "My Store"
      When user "Alice" permanently deletes website "My Store"
      Then the operation succeeds
      And website "My Store" should not exist
      And any in-progress deployment should be cancelled
      And all hosting resources for "My Store" should be removed
