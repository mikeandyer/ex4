Feature: Get Website
  As a user
  I want to get complete details of a specific website
  So that I can view its configuration, status, and credentials

  Background:
    Given user "Alice" authenticates successfully

  # ========== Preconditions ==========

  Rule: Precondition (State) - User must be authenticated
    Example: Unauthenticated user cannot view website
      Given user "Alice" creates website "My Blog"
      When unauthenticated user queries website "My Blog"
      Then the operation fails
      And error message should be "authentication required"

  Rule: Precondition (State) - User must own the website
    Example: Cannot view another user's website
      Given user "Bob" authenticates successfully
      And user "Bob" creates website "Bob's Site"
      When user "Alice" queries website "Bob's Site"
      Then the operation fails
      And error message should be "forbidden"

  Rule: Precondition (State) - Website must exist
    Example: Cannot view non-existent website
      When user "Alice" queries website with id "non-existent-id"
      Then the operation fails
      And error message should be "not found"

  Rule: Precondition (Parameter) - Website ID is required
    Example: Cannot query website without ID
      When user "Alice" queries website without id
      Then the operation fails
      And error message should be "websiteId is required"

  # ========== Postconditions ==========

  Rule: Postcondition (Response) - Complete website details should be returned based on status
    Example: User views website during provisioning
      Given user "Alice" creates website "My Blog"
      When user "Alice" queries website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field              | description               |
        | id                 | website identifier        |
        | name               | My Blog                   |
        | subdomain          | auto-generated subdomain  |
        | status             | PROVISIONING              |
        | currentStep        | current deployment step   |
        | progressPercentage | between 0 and 100         |
        | createdAt          | creation timestamp        |

    Example: User views website during deployment
      Given user "Alice" creates website "My Blog"
      And event: deployment started for website "My Blog"
      When user "Alice" queries website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field               | description                |
        | status              | DEPLOYING                  |
        | currentStep         | current deployment step    |
        | progressPercentage  | between 0 and 100          |
        | deploymentStartedAt | deployment start timestamp |

    Example: User views active website with credentials
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      When user "Alice" queries website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field                 | description           |
        | name                  | My Blog               |
        | status                | ACTIVE                |
        | progressPercentage    | 100                   |
        | wordpressUrl          | WordPress site URL    |
        | wpAdminUrl            | WP admin URL          |
        | wpAdminUser           | WP admin username     |
        | deploymentCompletedAt | completion timestamp  |

    Example: User views failed website with error
      Given user "Alice" creates website "My Blog"
      And event: deployment failed for website "My Blog" with error "Resource limit exceeded"
      When user "Alice" queries website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field        | value                   |
        | status       | FAILED                  |
        | errorMessage | Resource limit exceeded |

    Example: User views suspended website
      Given user "Alice" creates website "My Blog"
      And event: deployment completed for website "My Blog"
      And website "My Blog" is suspended
      When user "Alice" queries website "My Blog"
      Then the operation succeeds
      And query result should contain:
        | field  | value     |
        | status | SUSPENDED |
