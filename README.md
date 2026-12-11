# Caritas Secondary School — Complete Website & School Portal Starter

This package is a broad, responsive website and school-management foundation. It includes public pages, separate role portals, a Supabase database starter and setup guidance.

## Included
- Public website: Home, About, Academics, Admissions, Student Life, News, Contact.
- Login entry point and Student, Parent, Teacher and Administrator portal interfaces.
- Student onboarding policy: only school-approved admissions receive official accounts and matriculation numbers.
- Supabase SQL starter for profiles, roles, admissions, students, parents, classes, subjects, teachers, results, attendance, assignments, fees, payments, announcements, timetables and audit logs.
- Responsive styling and shared navigation.

## Critical status disclosure
The HTML portal pages are interface scaffolds, not a production school management system yet. Forms and portal actions are deliberately not represented as successfully saving data. No real authentication, database connection, result publication, payment processing, file upload, messaging or notification delivery is active until configured and tested.

## Setup
1. Create a new Supabase project for Caritas.
2. In Supabase SQL Editor, review and run `supabase/schema.sql`. Have a qualified developer review all policies before entering real student data.
3. In `js/config.js`, replace the placeholder project URL and publishable/anon key. Never put a service-role or secret key in browser code.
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
