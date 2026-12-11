# Caritas Secondary School — Complete Website & School Portal Starter

This package is a broad, responsive website and school-management foundation. It includes public pages, separate role portals, a Supabase database starter and setup guidance.

## Included
- Public website: Home, About, Academics, Admissions, Student Life, News, Contact, Gallery, Leadership, Calendar, FAQs, Policies, Careers and Alumni.
- Official school crest supplied by the user is installed as `assets/caritas-logo.jpg` and used in the site header and favicon.
- Login entry point and Student, Parent, Teacher and Administrator portal interfaces.
- Student onboarding policy: only school-approved admissions receive official accounts and matriculation numbers.
- Supabase SQL starter for profiles, roles, admissions, students, parents, classes, subjects, teachers, results, attendance, assignments, fees, payments, announcements, timetables and audit logs.
- Responsive styling and shared navigation.

## Critical status disclosure
The Supabase project URL and publishable key are configured. This update implements Supabase email/password sign-in, profile role lookup, role-based portal redirects and sign-out. Most school workflows remain unimplemented and must not be treated as production-ready. The HTML portal pages are interface scaffolds. Forms and portal actions do not save data. No real authentication, admissions processing, result publication, payment processing, file upload, messaging or notification delivery is active until implemented and tested.

## Setup
1. Create a new Supabase project for Caritas.
2. The owner has already created the initial database schema in the Caritas Supabase project. Do NOT run either SQL file in this ZIP; they are larger alternative drafts, not safe migrations for the existing database.
3. The supplied Caritas Supabase project URL and publishable key are already entered in both `js/config.js` and the legacy root `config.js`. Never put a service-role or secret key in browser code.
4. Configure Supabase Auth email settings, password reset, email invitation and redirect URLs.
5. Create the first administrator securely. Do not allow public visitors to assign themselves admin/teacher roles. Set roles through a trusted server-side process.
6. Implement Supabase client authentication and role checks. Apply least-privilege Row Level Security policies for every table and storage bucket.
7. Build server-side/Edge Function workflows for admission approval, account invitation, matric number generation, result approval/publication, report card generation and audit logging.
8. Integrate a payment provider using server-verified webhooks before accepting school fees online.
9. Add verified school information, approved photos, school policies, term dates, staff profiles and contact details.
10. Test with separate admin, teacher, student and parent accounts. Test that each role cannot view another user's private records.

## Matriculation number
Suggested format: `CSS/YYYY/00001`. The SQL includes a restricted function that checks the student's admission approval before issuing a number. Have the function and sequence permissions reviewed and ensure it is called only from a trusted approval workflow.

## Production checklist
- [ ] School leadership approves all content and policies.
- [ ] Privacy notice, child safeguarding policy, acceptable-use policy and data-retention policy are published.
- [ ] Domain, HTTPS, backups, monitoring and incident response are configured.
- [ ] RLS policies tested for every role and every sensitive table.
- [ ] Payment provider webhook signatures verified server-side.
- [ ] File uploads restricted by type, size, ownership and malware scanning.
- [ ] Admin MFA enabled and privileged actions audited.
- [ ] Accessibility, mobile performance and cross-browser tests completed.
- [ ] Data protection requirements applicable in Nigeria reviewed with qualified counsel.

## Important
Do not use this starter to store real student records or collect fees until the backend and security controls have been implemented and independently tested.

## School identity and content still required
The supplied crest reads `CARITAS Secondary School` and the motto `Love, Moral & Knowledge.` The website uses that motto. Before launch, provide and verify the school's physical address, official telephone/email, head of school and staff profiles, approved campus/student photos, admission requirements, term dates, policies, social links and any claims about accreditation, examination results or facilities. Do not publish invented details.

## V1 scope
This is the first public website and portal-interface release. Some pages contain clearly marked content prompts. The portals are still interface scaffolds; the database starter is not a completed production backend. Upgrade in stages after the public site is reviewed and published.


## IMPORTANT: Publish the updated public logo and website
1. Download and extract this ZIP on your device.
2. Open the extracted `caritas-secondary-school` folder.
3. Upload **the contents inside that folder** (including `index.html`, `assets`, `css`, and `js`) to the root of your GitHub Pages repository. Do not upload only the ZIP, and do not leave the website nested inside an extra folder unless your Pages settings publish that folder.
4. Confirm that `assets/caritas-logo.jpg` exists in the repository and that `index.html` is at the published site root.
5. After deployment, hard-refresh the website or open it in a private/incognito tab to avoid cached old files.

The official school crest is now displayed directly in the HTML header on every public page, rather than relying on JavaScript to insert the entire header. The portal and form features remain starter/demo interfaces until a secure backend is connected.
