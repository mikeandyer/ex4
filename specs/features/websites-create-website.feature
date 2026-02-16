Feature: Create Website
  As a user
  I want to request a new WordPress website
  So that the system begins provisioning it

  Background:
    Given user "Alice" authenticates successfully

  # ========== Preconditions ==========

  Rule: Precondition (State) - User must be authenticated
    Example: Unauthenticated user cannot create website
      When unauthenticated user creates a website named "My Blog"
      Then the operation fails
      And error message should be "authentication required"

  Rule: Precondition (State) - Free plan user can only create 1 website
    Example: Free plan user cannot create second website
      Given user "Alice" is on free plan
      And user "Alice" has created website "First Site"
      When user "Alice" creates a website named "Second Site"
      Then the operation fails
      And error message should be "free plan allows only 1 website"

  Rule: Precondition (Parameter) - Name is required
    Example: Cannot create website without name
      When user "Alice" creates a website without a name
      Then the operation fails
      And error message should be "name is required"

  Rule: Precondition (Parameter) - Name must not exceed 100 characters
    Example: Cannot create website with name exceeding 100 characters
      When user "Alice" creates a website with a name of 101 characters
      Then the operation fails
      And error message should be "name must not exceed 100 characters"

  Rule: Precondition (Parameter) - Description must be 3-100 words if provided
    Example: Cannot create website with description too short
      When user "Alice" creates a website with the following details:
        | name        | My Site |
        | description | Hi      |
      Then the operation fails
      And error message should be "description must be at least 3 words"

    Example: Cannot create website with description too long
      When user "Alice" creates a website with a description of 101 words
      Then the operation fails
      And error message should be "description must not exceed 100 words"

  Rule: Precondition (Parameter) - Industry must be valid if provided
    Example: Cannot create website with invalid industry
      When user "Alice" creates a website with the following details:
        | name     | My Site         |
        | industry | InvalidIndustry |
      Then the operation fails
      And error message should be "industry must be a valid IndustryType"

  # ========== Postconditions ==========

  Rule: Postcondition (State) - Website should be created and deployment started
    Example: User creates a website with basic info
      When user "Alice" creates a website named "My Blog"
      Then the operation succeeds
      And website "My Blog" should exist for user "Alice"
      And website "My Blog" status should be "PROVISIONING"
      And website "My Blog" should have a unique subdomain
      And WebsiteCreated event should be triggered with:
        | field     | description        |
        | websiteId | My Blog's id       |
        | userId    | Alice's user id    |
        | createdAt | creation timestamp |

    Example: User creates a website with full details
      When user "Alice" creates a website with the following details:
        | name        | Coffee Shop Site                    |
        | description | A cozy coffee shop in downtown area |
        | industry    | Food & Beverage                     |
      Then the operation succeeds
      And website "Coffee Shop Site" should exist for user "Alice"
      And website "Coffee Shop Site" status should be "PROVISIONING"
      And website "Coffee Shop Site" should have a unique subdomain
      And website "Coffee Shop Site" industry should be "Food & Beverage"
