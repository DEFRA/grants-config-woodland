# grants-config-woodland

## 1.52.1

### Patch Changes

- df1b778: TGC-1998: Woodland - Applicants who have accepted their agreement now see the "Agreement offer accepted" page, with a link to their signed agreement, while the application is awaiting Forestry Commission review (STATUS_APPLICATION_AWAITING_FC) and while the claim is being prepared (STATUS_PREPARING_CLAIM). Before this they were sent to the "Application submitted" page, which had no link to the agreement and said we would be in contact to offer one. Existing applicants pick this up at their next login.

## 1.52.0

### Minor Changes

- 822efff: FGP-1718: Woodland Management Plan - Remove the customer name from the "Parties to the agreement" section of the agreement document, so it starts with the business name. Agreements are often offered and accepted by an agent acting for the farmer, so the stored customer name can be the agent rather than the agreement holder. The electronic signature section is unchanged. Agreements still on offer pick this up from the latest same-major agreement config; accepted agreements keep the exact version they were accepted on.

## 1.51.2

### Patch Changes

- b14206b: TGC-1964: Woodland Management Plan - Add 25 users to Woodland Management Plan (tranche 28). Bump the allowlist file.

## 1.51.1

### Patch Changes

- 76226a6: TGC-1947: Woodland Management Plan - Add 28 users to Woodland Management Plan (tranche 27). Bump the allowlist file.

## 1.51.0

### Minor Changes

- 4be0d02: Promote the Woodland Management Plan claims workflow from the next configuration to the default GAS and Casework configurations. Remove the GAS, Casework, agreement and payment next variants; the agreement and payment defaults already contain the same definitions.

  For the dev rollout, clear CONFIGURATION_VARIANT on GAS and Casework before deploying this release and reset the affected Woodland test data. Validate the claims journey using a fresh application.

## 1.50.1

### Patch Changes

- 6bd728e: Add explicit Woodland Management Plan agreement and payment definitions for the next configuration variant. These copy the standard definitions unchanged so GAS can register them when strict variant selection is enabled.

## 1.50.0

### Minor Changes

- 91dd4da: Update test setup and change expectation

## 1.49.12

### Patch Changes

- 7b3a436: Keep the Woodland Management Plan GAS next workflow in claim preparation after Forestry Commission approval. Map Casework's preparing-claim event to STATUS_PREPARING_CLAIM and allow that transition from Forestry Commission review, so claiming remains unavailable until Casework completes preparation.

## 1.49.11

### Patch Changes

- 27f3e30: Raise the minimum area of woodland aged ten years or over to 0.5 hectares to match Land Grants API eligibility validation.

## 1.49.10

### Patch Changes

- e9e921b: TGC-1917: Woodland Management Plan - Add 20 users to Woodland Management Plan (tranche 26, env var not updated during release)

## 1.49.9

### Patch Changes

- 6b128d7: TGC-1917: Woodland Management Plan - Add 20 users to Woodland Management Plan (Tranche 26)

## 1.49.8

### Patch Changes

- 7773580: TGC-1869 - Upgrade nodejs

## 1.49.7

### Patch Changes

- 37bfa40: TGC-1873 - Fix support email on check details page

## 1.49.6

### Patch Changes

- 8c03625:

## 1.49.5

### Patch Changes

- 11c5a74: take original total hectares from the agreement's PA3 quantity

## 1.49.4

### Patch Changes

- 7e423d0:

## 1.49.3

### Patch Changes

- 4a97ae6: add total hectares to entitlement template

## 1.49.2

### Patch Changes

- d4a3269: feat(TGC-1843): Updated wording for WMP

## 1.49.1

### Patch Changes

- ab5ee5c: Correct Woodland claim preparation outcome labels so completed tasks show Completed on the task list and the radios show Created or Notification sent.

## 1.49.0

### Minor Changes

- 1d7212c: FGP-1576: Terminate accepted agreements when customers withdraw during Forestry Commission review. Use fromStatus on the two terminated response mappings to preserve rejection and withdrawal as separate application outcomes. Requires GAS support for fromStatus before this config is activated.

## 1.48.2

### Patch Changes

- 512b8c6: Show the quantity unit alongside submitted Woodland claims in Caseworking.

## 1.48.1

### Patch Changes

- 70fd449: Set the Woodland agreement serviceTitle to "Woodland Management Plan", so the service navigation on GAS-driven agreement pages no longer says "Farm payments".

  Requires the fg-gas-backend FGP-1531 change to be deployed first: earlier GAS versions reject agreement definitions with a serviceTitle.

## 1.48.0

### Minor Changes

- 62ace57: Replace the Forestry Commission outcome task with a three-way decision page (Approve / Reject / Withdraw) in the CW next workflow. Add a matching STAGE_FC_REVIEWING stage to the GAS next config with external status mappings for CW decisions and Agreement Service termination/withdrawal responses. Extend the agreement definition so accepted agreements can be terminated or withdrawn. Add legacy GAS mappings from STAGE_AGREEMENT_ACCEPTED for in-flight cases at Forestry Commission review.
- 4e62ef6: Restrict WMP casework phases and stages to specific roles: PHASE_PRE_AWARD requires ROLE_WMP and ROLE_WMP_ASSESSOR, and STAGE_FC_REVIEWING and PHASE_CLAIM require ROLE_WMP and ROLE_WMP_CLAIMS.

## 1.47.0

### Minor Changes

- 804996a: Replace the Forestry Commission outcome task with a three-way decision page (Approve / Reject / Withdraw) in the CW next workflow. Add a matching STAGE_FC_REVIEWING stage to the GAS next config with external status mappings for CW decisions and Agreement Service termination/withdrawal responses. Extend the agreement definition so accepted agreements can be terminated or withdrawn. Add legacy GAS mappings from STAGE_AGREEMENT_ACCEPTED for in-flight cases at Forestry Commission review.

### Patch Changes

- dfd7058: Changes on user data and avoid running tests if images aren't reachable

## 1.46.0

### Minor Changes

- 8f84ea8: Source allowlist from external

## 1.45.1

### Patch Changes

- 1f6543f: Show submitted claims in a conditional Claims tab in Caseworking, including multiple claims with their reference, type, submission date, status, quantity and amount.

## 1.45.0

### Minor Changes

- 681ab00: Stop the woodland claim being offered to the applicant before Casework has completed the claim-prep task, in gas.next.json only.

  Approving the Forestry Commission review moves the Casework case to PHASE_CLAIM:STAGE_PREPARE_CLAIM:STATUS_PREPARING_CLAIM, but GAS mapped that straight to PHASE_CLAIM:STAGE_AWAITING_CLAIM:STATUS_AWAITING_CLAIM. Because the entitlement was both available and claimable at STATUS_AWAITING_CLAIM, the claim appeared in Grants UI as soon as the entitlement was created in Grant Ops. If the applicant claimed at that point, GAS moved to STATUS_CLAIM_COMPLETE and Casework rejected the update ("transition does not exist"), leaving the two services holding different states for the case.

  Changes, all in configurations/woodland/gas/gas.next.json:

  - Add GAS stage PHASE_CLAIM:STAGE_PREPARE_CLAIM with status STATUS_PREPARING_CLAIM, valid from PHASE_PRE_AWARD:STAGE_AGREEMENT_ACCEPTED:STATUS_AGREEMENT_ACCEPTED.
  - Map Casework's STATUS_PREPARING_CLAIM to that new status instead of STATUS_AWAITING_CLAIM.
  - Add STAGE_PREPARE_CLAIM to the PHASE_CLAIM section of externalStatusMap, so that an application sitting at the new status still acts on Casework's ACTION_CLAIM_PREP_COMPLETE. Mappings are resolved against the application's current phase and stage, so without this entry the event would be dropped.
  - Allow STATUS_AWAITING_CLAIM from either STATUS_PREPARING_CLAIM or STATUS_AGREEMENT_ACCEPTED, and keep a mapping for Casework's STATUS_AWAITING_CLAIM at STAGE_AGREEMENT_ACCEPTED, so a caseworker who completes the claim-prep task before GAS has seen STATUS_PREPARING_CLAIM is still handled.
  - Make the PA3 entitlement available at both STATUS_PREPARING_CLAIM and STATUS_AWAITING_CLAIM, so the entitlement can be created during claim prep and for records already at STATUS_AWAITING_CLAIM. claimableAt and claims.onClaimApproval stay on STATUS_AWAITING_CLAIM, so the claim only opens once Casework has completed the task.

  Only environments running CONFIGURATION_VARIANT=next are affected. gas.json, cw.json and cw.next.json are unchanged, and no GAS or Casework code changes are needed.

  Released as a minor so that existing woodland applications and cases, which roll forward within the same major, pick up the fix. Records already diverged (GAS at STATUS_AWAITING_CLAIM or STATUS_CLAIM_COMPLETE while Casework is at STATUS_PREPARING_CLAIM) are not repaired by this change and still need a data fix.

## 1.44.2

### Patch Changes

- 877a7f6: Adding latest tranche of allowed SBIs

## 1.44.1

### Patch Changes

- 28e0664: Use ROLE_WMP_ADMIN for Woodland Management Plan administration, consistent with the other WMP caseworking roles.

## 1.44.0

### Minor Changes

- 34b593b: Configure ROLE_WOODLAND_ADMIN as the Caseworking role required to administer the Woodland grant in GPA.

## 1.43.4

### Patch Changes

- b5058d0: Add 17 users to the Woodland prod allowlist

## 1.43.3

### Patch Changes

- bfec383: Remove CRNs from existing allowlist

## 1.43.2

### Patch Changes

- fc516f2: variant version

## 1.43.1

### Patch Changes

- fef493e: update schemeCode for payments config

## 1.43.0

### Minor Changes

- 87e8185: Add claims.requiredRoles to the woodland grant definition to restrict platform admin claims access by CW role

## 1.42.0

### Minor Changes

- d9812f8: Create a no change version to bring versioning back in line

## 1.42.0

### Minor Changes

- ba74f46: restrict WMP claim preparation tasks to ROLE_WMP_CLAIMS

## 1.41.0

### Minor Changes

- b99802d: restrict WMP claim preparation tasks to ROLE_WMP_CLAIMS

## 1.40.16

### Patch Changes

- 9f8b356: variant

## 1.40.15

### Patch Changes

- 2f81e7d: updating variant

## 1.40.14

### Patch Changes

- 86a7c03: enabling variant on test env

## 1.40.13

### Patch Changes

- d5afa0c: FGP-1486: Enable withdrawal of offered Woodland agreements in the default and next configurations and remove the temporary withdrawal variants.

## 1.40.12

### Patch Changes

- f569da4: Add latest tranch of users

## 1.40.11

### Patch Changes

- 1c9d8fa: reverting variant on test env

## 1.40.10

### Patch Changes

- 8afef27: GRALS-6: Recognise STATUS_APPLICATION_WITHDRAWN in the Woodland Grants UI redirect so customers can reapply after withdrawal, while retaining legacy APPLICATION_WITHDRAWN support.

## 1.40.9

### Patch Changes

- 6acbb81: GRALS-6: Hide the empty task-group message and remove the duplicate Back to applications link after withdrawal, retaining the existing breadcrumb navigation.

## 1.40.8

### Patch Changes

- 2f87150: GRALS-6: Show withdrawal progress with a Refresh page button and a completion message with a Back to applications link in the casework withdrawal variant.

## 1.40.7

### Patch Changes

- 95ac468: Prefix withdrawal variant statuses with STATUS_ and remove the workflow transition from withdrawal requested to agreement accepted.

## 1.40.6

### Patch Changes

- 5968136: Republish the withdrawal variant so environments selecting it can load a fresh config version. Clarify that withdrawal requests await agreement withdrawal confirmation.

## 1.40.5

### Patch Changes

- 7aeffc5: Add a withdrawal configuration variant based on the default casework, GAS and agreement configurations so caseworkers can try withdrawing offered Woodland Management Plan agreements without changing the default or next configurations.

## 1.40.4

### Patch Changes

- 31e7047: enable variant on test env

## 1.40.3

### Patch Changes

- 56e99ca: Add CRN [removed] to Prod allowlist
- a865d02: reverting variant version

## 1.40.2

### Patch Changes

- 97a8362: Complete Woodland applications in GAS only after their final available claim, and acknowledge Caseworking claim-status echoes without treating them as unknown transitions.

## 1.40.1

### Patch Changes

- ee67f6a: Render the Grants Platform admin link correctly in the Woodland Management Plan claim preparation task.

## 1.40.0

### Minor Changes

- fd7bb39: Remove the TASK_SITI_REFERENCE task from TASK_GROUP_CRM_RECORD in PHASE_PRE_AWARD:STAGE_AGREEMENT_ACCEPTED in the woodland CW workflow definition, in both cw.json and cw.next.json. The Forestry Commission now accepts the WMP-xxx-xxx case reference directly, so caseworkers no longer need to capture the 7 digit SitiAgri reference before forwarding an application. No data migration: cases that already captured a reference keep it, and the case details banner configuration is unchanged so a previously captured reference is still displayed.

## 1.39.2

### Patch Changes

- 9ba0dae: Extend Prod allowlist

## 1.39.1

### Patch Changes

- 245ceb1: Correct the CW claim-preparation status mapping in the next Woodland Management Plan GAS configuration.

## 1.39.0

### Minor Changes

- 1d5416b: variant version

## 1.38.1

### Patch Changes

- 4c56d29: Permissions pages - copy change

## 1.38.0

### Minor Changes

- 77c6f1c: Add PHASE_CLAIM to the woodland GAS grant definition and CW workflow definition for the claims journey. GAS: remove STAGE_APPLICATION_COMPLETED and STAGE_PREPARE_CLAIM from PHASE_PRE_AWARD, update externalStatusMap with new PHASE_CLAIM mapping, and update entitlementTemplates availableAt to reference the new claim position. CW: re-target ACTION_APPROVE_FC_REVIEW into PHASE_CLAIM:STAGE_PREPARE_CLAIM, add three new claim stages (STAGE_PREPARE_CLAIM, STAGE_AWAITING_CLAIM, STAGE_CLAIM_COMPLETE) with claim-preparation tasks and transitions.

## 1.37.1

### Patch Changes

- bf1868c: Version bump to trigger grants-ui-backend ingestion

## 1.37.0

### Minor Changes

- dcbb10e: Rename surveyLabel to shortName in config

## 1.36.1

### Patch Changes

- 3107a87: Update claim permission page copy

## 1.36.0

### Minor Changes

- 1dd76cc: Support for claim submission to GAS

## 1.35.0

### Minor Changes

- 92387da: Extend allowlist for Prod

## 1.34.0

### Minor Changes

- eb4e76d: Add the GAS Payment definition, so a submitted Claim raises a Payment

## 1.33.0

### Minor Changes

- deed6c0: Update WMP journey for common land pages: reword grazing rights question and add conditional common land guidance page

## 1.32.0

### Minor Changes

- d064581: Woodland Management Plan - Add 20 users to WMP

## 1.31.0

### Minor Changes

- 07ceb98: Update check-details to use new config.rpaDetails component

## 1.30.0

### Minor Changes

- cb75660: Add 15 new users to WMP in prod

## 1.29.0

### Minor Changes

- 605e907: fix the jsonata path

## 1.28.3

### Patch Changes

- aeb722a: Update CYA labels for WMP application (TGC-1563)

## 1.28.2

### Patch Changes

- 64a7a73: adds help text

## 1.28.1

### Patch Changes

- 25379af: TGC-1632: Redirect all agreement-stage GAS statuses to /agreement. The redirect rule only matched STATUS_AGREEMENT_OFFERED and STATUS_APPLICATION_COMPLETED, so any application in STATUS_AGREEMENT_ACCEPTED falls through to the confirmation page

## 1.28.0

### Minor Changes

- ae6db12: Add new CRNs/SBIs to the prod allowlist

## 1.27.0

### Minor Changes

- ebf4aca: Add Woodland GAS claim lifecycle stages, entitlement templates, and claim.claimableAt so GAS can validate claim submissions.

## 1.26.2

### Patch Changes

- 3b5d00d: Use the case-aware route when caseworkers view Woodland GAS agreements.

## 1.26.1

### Patch Changes

- c80adb2: Migrate every Woodland Management Plan agreement page to explicit component trees.

## 1.26.0

### Minor Changes

- e63fcd6: Amend allowlist CRNs

## 1.25.2

### Patch Changes

- 89f0ad8: Align the accepted agreement page links, heading and spacing with the legacy journey.

## 1.25.1

### Patch Changes

- cd8100e: Lowercase the capital items agreement title to match the legacy agreement.

## 1.25.0

### Minor Changes

- f3a6842: Add new CRNs/SBIs to the prod allowlist

## 1.24.0

### Minor Changes

- f610658: adds pages to woodland grant

## 1.23.0

### Minor Changes

- be11ea3: Claims permissions

## 1.22.2

### Patch Changes

- 614ed2d: Align Woodland agreement links, lists, tables and duration with the legacy document.

## 1.22.1

### Patch Changes

- 7ca6413: Style Woodland agreement headers consistently with legacy agreements.

## 1.22.0

### Minor Changes

- 085df42: Add the Woodland GAS agreement definition (FGP-1369)

## 1.21.0

### Minor Changes

- 7676efc: Adds config schema for FGP-1355

## 1.20.1

### Patch Changes

- 2936ce4: Add new users to allowlist for Tranche 12

## 1.20.0

### Minor Changes

- fa199ca: update entitlement template for woodland

## 1.19.0

### Minor Changes

- 5360a1a: Add entitlement block and claim phase to WMP grant definition

## 1.18.0

### Minor Changes

- 1a349fa: WMP-Add 22 users to Woodland Management Plan

## 1.17.1

### Patch Changes

- 3e7f279: Update label to remove duplicate "Enter" text on SitiAgri task

## 1.17.0

### Minor Changes

- 6c9cfd3: Survey config

## 1.16.0

### Minor Changes

- f9fb864: Claims journey with payment strategy

## 1.15.0

### Minor Changes

- 2d8d882: Adds new task to capture siti agri ref

## 1.14.0

### Minor Changes

- 70aa23e: Woodland claims journey & move ConfirmationPageController config to page-level

## 1.13.0

### Minor Changes

- 0f87bb3: Move the declaration page copy into the page's `config:` block and drop the `view:` override, so the page renders from the unified grants-ui declaration template. The page heading now comes from the page `title` rather than a duplicate `config.heading`. Presentation only — the heading, button label, body copy, support panel and submitted hidden fields are unchanged.

## 1.12.1

### Patch Changes

- 8c9e2f3: Update allowlist entries

## 1.12.0

### Minor Changes

- 071302b: rename statusOptions to valueOptions

## 1.11.2

### Patch Changes

- c647156: Use the supported four-decimal formatter for Woodland parcel areas.

## 1.11.1

### Patch Changes

- 85dbdb5: Replace hardcoded ext-test environment in cw internalUrl with %ENVIRONMENT% placeholder

## 1.11.0

### Minor Changes

- 3bb2418: Add claims journey redirects for status_awaiting_claim and status_claim_complete GAS statuses

## 1.10.0

### Minor Changes

- b137e87: gas cw latest config

## 1.9.4

### Patch Changes

- 285bb4b: pathc 2

## 1.9.3

### Patch Changes

- 37f548c: doemo1

## 1.9.2

### Patch Changes

- 3f8e862: demo

## 1.9.1

### Patch Changes

- 7c7f10b: adding patch version

## 1.9.0

### Minor Changes

- 38a6c6c: Adding new SBI/CRN pairs to allowlist

## 1.8.0

### Minor Changes

- acd32bb: Whitelist new batch of users for woodland

## 1.7.1

### Patch Changes

- 6aca86f: Persist returned-to-customer page for steady state REOPENED status

## 1.7.0

### Minor Changes

- f4ee73a: updating gas and cw config version

## 1.6.0

### Minor Changes

- 77e1f02: fixing environment variable issue

## 1.5.0

### Minor Changes

- e79445c: cb woodland changes

## 1.4.0

### Minor Changes

- cce8f90: Add return to customer redirect and landing page

## 1.3.1

### Patch Changes

- 975f879: Add CRNs/SBIs to allowlist

## 1.3.0

### Minor Changes

- 23bbb26: Adding new sbi/crn entries to woodland allowlist config file

## 1.2.0

### Minor Changes

- d8cf08f: Adding description and urls for grant config

## 1.1.0

### Minor Changes

- d690dae: Updating latest sbi/crns from cdp-app-config

## 1.0.1

### Patch Changes

- b696b4b: Changed "Woodland Management Plan" to "Apply for a woodland management plan (WMP)"

## 1.0.0

### Major Changes

- e22d5bc: Migrate to config broker

## 0.7.1

### Patch Changes

- b5bed17: Add exclusion path for print submitted application page

## 0.7.0

### Minor Changes

- c62ac1a: Add print submitted application controller

## 0.6.0

### Minor Changes

- df5e424: Add confirmation page

## 0.5.1

### Patch Changes

- ec0d128: Remove details component from task list page

## 0.5.0

### Minor Changes

- a44eddc: Adding config for new allowlist endpoint

## 0.4.0

### Minor Changes

- 17ed49e: feat(GRAN-8): import configuration from old config repo

## 0.3.0

## Below is copied in from the old config repo, see: https://github.com/DEFRA/grant-config-woodland

## 0.3.1

### Patch Changes

- ff5703f: Release the updates to the GAS config

## 0.3.0

### Minor Changes

- 920a586: GSDS-390 move PA3 action from 'grant-config-woodland'

## 0.2.0

### Minor Changes

- 7b1be00: Add PA3 action config

## 0.1.1

### Patch Changes

- 7005d86: Update woodland config to latest. Run grants-ui journey tests when config changes

## 0.1.0

### Minor Changes

- dee2ee2: Woodland config includes CW and GAS

## 0.0.3

### Patch Changes

- 855ae92: Enable protected workflow

## 0.0.2

### Patch Changes

- f8dc7d1: Add woodland grants-ui config

## 0.0.1

### Patch Changes

- 54ca6e1: Create repo files
