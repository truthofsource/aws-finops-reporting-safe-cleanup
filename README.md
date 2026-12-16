# AWS Cost Optimization with FinOps Reporting and Cleanup Planning

[![AWS Cost Optimization with FinOps Reporting and Cleanup Planning](docs/diagrams/architecture.png)](docs/diagrams/architecture.svg)

[View SVG](docs/diagrams/architecture.svg) · [Download PNG](docs/diagrams/architecture.png) · [Edit in draw.io](docs/diagrams/architecture.drawio)

## The Business Problem

A cost total can be accurate while still leaving owners unable to tell which resources should be retired.

## What Was Built

Cost Explorer → Regional inventory → Reconciliation → Cleanup review. The diagram follows the implementation and verification sequence.

**Terraform source.** The [tag check](terraform/tag-gate/main.tf) validates four inputs on a local Terraform fixture. It checks that the expiration date is a valid calendar date. A date in the past can still pass. Account-wide enforcement, cost reports and deletion approvals are separate controls.

From the repository root, run these commands with Terraform 1.4 or later in Bash. Run the examples in a fresh checkout with no saved state or automatic variable files. The empty-tag plan should stop with the required-tag message. The populated plan should propose one local fixture. Neither plan contacts AWS.

```bash
terraform -chdir=terraform/tag-gate init -backend=false
terraform -chdir=terraform/tag-gate plan -input=false -var='tags={}'
terraform -chdir=terraform/tag-gate plan -input=false \
  -var='tags={Project="finops-demo",Environment="sandbox",Owner="platform",ExpiresOn="2099-12-31"}'
```

## Tools Used and What They Do

| Component | Responsibility |
| --- | --- |
| Cost Explorer | Collect daily estimated charges. |
| Regional inventory | Identify resource owners. |
| Reconciliation | Compare grouped and total amounts. |
| Cleanup review | Approve specific targets. |

## Step by Step

### Step 1 — Prepare the test

Set the reporting interval, cost metric, credit handling and currency. Run grouped and ungrouped queries with the same filters.

### Step 2 — Implement the control

Inventory chargeable resources in the chosen region and label the coverage. Separate missing allocation tags from zero spend.

### Step 3 — Verify the outcome

Reconcile totals by day before naming cleanup candidates. Require an owner, dependency check and live identity check for each removal.

## Verification Command

Supply the identified fixture volume and inventory region. State and attachments are two inputs; also check the ownership, retain tag and explicit approval in the cleanup ledger.

```bash
aws ec2 describe-volumes --region "$AWS_REGION" --volume-ids "$VOLUME_ID" --query 'Volumes[].{State:State,Attachments:Attachments,Tags:Tags}'
```

## Proof It Works

The recorded estimated total was $13.31 for the sampled period and daily sums reconciled. All returned spend was unallocated by project; inventory covered one region while the bill covered all regions.

The cleanup ledger excluded the retained volume and deleted the separately approved expired, unattached fixture. A repeat check skipped the already absent target. The retained control was removed later under explicit teardown, separately from the cleanup policy.

## Troubleshooting Lessons

A linked account may query costs and still lack access to tag activation status. Avoid assigning unattributed costs to resources solely by name.

## Scope and Closeout

The $13.31 figure was estimated historical usage for the sampled interval, not a current bill or monthly savings estimate.

## Scaling and Tradeoffs

Aggressive cleanup can save money while deleting resources intentionally held for recovery. Report candidates first and give an owner authority over each removal.

Reconcile cost by account, interval and currency, and report inventory coverage by region. Track unattributed spend separately and allow estimated billing data to settle before measuring savings.

## Before Production

Run a report-only cycle with retained, shared and unowned fixtures. Verify exclusions, approval, repeat-run behavior and the next billing period before claiming realized savings.

## Cost and Cleanup

Keep reporting separate from deletion. A stopped instance may retain billable volumes, and shared NAT or load balancers need owner review.
