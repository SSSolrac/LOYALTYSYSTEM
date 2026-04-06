# Jian Reyes Sprint 4 Recreate Prompt

Use this prompt to recreate Jian Reyes' assigned Sprint 4 frontend scope exactly as implemented in this project.

## Owner

- Name: `Jian Reyes`

## Assigned Tasks

1. `Campaign Management UI Refinement`
2. `Member Segmentation Builder UX`

## Source Basis

This recreate prompt is based on:

- `Squad 3_SPRINT 4 TASKS DEPLOYMENT.pdf`
- `Squad 3_SPRINT 4 TASKS DEPLOYMENT (1).pdf`
- `Squad 3_SPRINT 4 TASKS DEPLOYMENT (2).pdf`
- the task screenshot showing Jian Reyes assigned to:
  - `LYL-S4-002: Campaign Management UI Refinement`
  - `LYL-S4-003: Member Segmentation Builder UX`

## Required Output

Recreate the following frontend/UI work inside the existing CentralPerk admin system.

---

## 1. Campaign Management UI Refinement

### Frontend Location

- `Admin panel > Rewards > Campaigns`

### Main File

- `src/app/admin-panel/pages/rewards.tsx`

### Acceptance Criteria

- 3-step wizard
- A/B setup in step 2
- ROI and redemption rate inline in campaign list
- tabbed performance view

### Exact UI Requirements

Add a `Campaign Creation Wizard` section with:

- `Step 1: Basic Info`
- `Step 2: Targeting`
- `Step 3: Budget & Schedule`

Step details:

- Step 1 should contain:
  - Campaign Code
  - Campaign Name
  - Type
  - Reward Link
  - Description
  - Banner Title
  - Banner Message

- Step 2 should contain:
  - Product Scope
  - Eligible Tiers
  - embedded `A/B test setup`

- A/B test setup in Step 2 must include:
  - `Enable A/B test`
  - `Audience Split`
  - `Success Metric`
  - `Variant A`
  - `Variant B`

- Step 3 should contain:
  - Multiplier
  - Bonus Points
  - Minimum Purchase
  - Flash Quantity Limit
  - Countdown Label
  - Queue push notifications after save
  - Start date/time
  - End date/time

### Campaign List Requirements

Add a campaign list/table that shows inline:

- Campaign
- Type
- Status
- Points Awarded
- Redemptions
- `ROI`
- `Redemption Rate`

### Performance View Requirements

Add a tabbed `Performance View` for the selected campaign with visible tabs:

- `Overview`
- `Audience`
- `Engagement`
- `Financials`

Behavior:

- selected campaign should persist while switching tabs
- selected time window/filter should persist while switching tabs

### Screenshot Proof Needed

Capture:

1. Campaign wizard shell with all step indicators visible
2. Step 2 with A/B setup clearly shown
3. Campaign list/table with `ROI` and `Redemption Rate`
4. Tabbed performance view with all four tabs visible

---

## 2. Member Segmentation Builder UX

### Primary Frontend Location

- `Admin panel > Members`

### Screenshot Guide Location

- `Admin panel > Activity`

### Main Files

- `src/app/admin-panel/pages/members.tsx`
- `src/app/admin-panel/pages/activity.tsx`

### Acceptance Criteria

- debounced live member count preview
- visually distinct AND/OR toggle
- readable condition chips
- recalculation timestamp
- duplicate-name validation

### Exact UI Requirements For Members Page

Add a `Member Segmentation Builder` section with:

- section title: `Member Segmentation Builder`
- subtitle describing live preview, readable chips, and clear AND/OR logic
- `Last recalculated` timestamp card
- `Segment name` input
- `Description` input
- `Logic mode` control

### Logic Mode Requirements

Provide an `AND/OR` toggle that is clearly visually distinct:

- active state should stand out
- inactive state should remain readable

### Builder Condition Requirements

Render condition rows with:

- `Field`
- `Operator`
- `Value`
- `Remove`

Each condition row must also show:

- a readable chip preview such as:
  - `Tier is Gold`
  - `Last Activity is within 30 days`

### Live Preview Requirements

Provide a visible `Live member count preview` card with:

- a debounced update behavior
- visible count
- descriptive preview text

### Duplicate Name Validation

Under `Segment name`, show:

- `A segment with this name already exists.`

when the typed builder segment name matches an existing custom segment name.

### Recalculation Timestamp

Show a visible:

- `Last recalculated`

timestamp in the builder UI.

### Add Condition / Save Controls

Show both:

- `Add Condition`
- `Save Builder Segment`

### Row / Alignment Notes

The builder row styling should reflect the final conversation updates:

- `Field`, `Operator`, and `Value` use aligned input boxes
- `Remove` should visually align with the input row
- `Remove` should use the narrower action-button style shown in the sample image, not a full equal-width input column
- labels should not feel cramped against their input boxes

### Screenshot Guide Proof Needed In Activity

Add a screenshot-proof version of the builder to:

- `Admin panel > Activity`

This guide-alignment section must visibly show:

1. live member count preview
2. AND/OR toggle
3. readable condition chips
4. `Last recalculated` timestamp
5. duplicate-name validation state

### Screenshot Proof Needed

Capture:

1. builder shell with live preview visible
2. AND/OR toggle state clearly visible
3. readable chips
4. timestamp area
5. duplicate-name validation message

---

## 3. Supporting Time Picker Requirement

### Supporting File

- `src/components/calendar-date-time-picker.tsx`

### Required UI Detail

In the time picker:

- keep the existing time picker structure
- show `am/pm` visibly in the displayed hour/time selection
- do not replace it with a separate bulky period picker if not needed

---

## Final Completion Standard

This scope is only considered complete when:

- `Campaign Management UI Refinement` is visible in `Admin panel > Rewards > Campaigns`
- `Member Segmentation Builder UX` is visible in `Admin panel > Members`
- screenshot-guide proof for the builder is also visible in `Admin panel > Activity`
- TypeScript passes with:

```bash
npx tsc --noEmit
```

## Current Integrated Files

If the implementation already exists, verify these files first:

- `src/app/admin-panel/pages/rewards.tsx`
- `src/app/admin-panel/pages/members.tsx`
- `src/app/admin-panel/pages/activity.tsx`
- `src/components/calendar-date-time-picker.tsx`

## One-Line Goal

Recreate Jian Reyes' full Sprint 4 assigned frontend scope exactly, including feature implementation, UI polish, and screenshot-guide alignment.
