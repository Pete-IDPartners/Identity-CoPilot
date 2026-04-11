# Learning Management System — Role-Permission Matrix
## Last updated: 2026-01-15
## Author: Training Department

## Roles
- **Student**: Enrolled learners
- **Instructor**: Course creators and teachers
- **Teaching Assistant (TA)**: Assists instructors, limited grading authority
- **Department Head**: Manages instructors and curriculum
- **Platform Admin**: Full system administration

## Course Access

| Action | Student | Instructor | TA | Dept Head | Admin |
|--------|---------|------------|-----|-----------|-------|
| Browse course catalog | ✅ | ✅ | ✅ | ✅ | ✅ |
| Enroll in course (self) | ✅* | ❌ | ❌ | ❌ | ✅ |
| View enrolled course content | ✅ | ✅ | ✅ | ✅ | ✅ |
| Create course | ❌ | ✅ | ❌ | ✅ | ✅ |
| Edit course content | ❌ | ✅** | ✅** | ✅ | ✅ |
| Delete course | ❌ | ❌ | ❌ | ✅ | ✅ |
| Archive course | ❌ | ✅** | ❌ | ✅ | ✅ |
| View course analytics | ❌ | ✅** | ❌ | ✅*** | ✅ |

*Students can only self-enroll in courses marked as "open enrollment". Courses marked as "restricted" require instructor approval.
**Instructors and TAs can only edit/view analytics for courses they are assigned to.
***Department heads can view analytics for all courses in their department.

## Assignment & Grading

| Action | Student | Instructor | TA | Dept Head | Admin |
|--------|---------|------------|-----|-----------|-------|
| Submit assignment | ✅ | ❌ | ❌ | ❌ | ❌ |
| View own grades | ✅ | N/A | N/A | N/A | N/A |
| Grade assignments | ❌ | ✅** | ✅**** | ❌ | ❌ |
| Override grades | ❌ | ✅** | ❌ | ✅*** | ✅ |
| View class grades | ❌ | ✅** | ✅**** | ✅*** | ✅ |
| Export grade reports | ❌ | ✅** | ❌ | ✅*** | ✅ |

****TAs can only grade assignments for courses they are assigned to, and only for assignments the instructor has designated as "TA-gradeable".

## User Management

| Action | Student | Instructor | TA | Dept Head | Admin |
|--------|---------|------------|-----|-----------|-------|
| Update own profile | ✅ | ✅ | ✅ | ✅ | ✅ |
| View student roster | ❌ | ✅** | ✅** | ✅*** | ✅ |
| Enroll/remove students | ❌ | ✅** | ❌ | ✅*** | ✅ |
| Assign TAs to courses | ❌ | ✅** | ❌ | ✅ | ✅ |
| Create user accounts | ❌ | ❌ | ❌ | ❌ | ✅ |
| Deactivate accounts | ❌ | ❌ | ❌ | ❌ | ✅ |
| Reset passwords | ❌ | ❌ | ❌ | ❌ | ✅ |

## Additional Constraints

1. **Late submission policy**: Students can submit assignments up to 48 hours after the deadline with an automatic 10% penalty per day. After 48 hours, submissions are rejected unless the instructor grants an extension.
2. **Grade dispute window**: Students can dispute grades within 14 days of posting. After 14 days, grades are finalized and can only be changed by the department head.
3. **Course capacity**: Self-enrollment is blocked once a course reaches its maximum capacity. Instructors can override the cap for up to 10% additional students.
4. **Academic integrity**: If a student is flagged for academic integrity violation, their assignment submission privileges are suspended until the case is resolved by the department head.
5. **Data retention**: Course materials and grades must be retained for 5 years after course completion. Only admins can purge data older than this.
