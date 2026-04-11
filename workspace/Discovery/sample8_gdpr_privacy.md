# Data Privacy and GDPR Compliance Requirements
## Patient Health Data Portal
## Version 1.2 — Approved by DPO, 2026-01-30

### 1. Lawful Basis and Consent

1.1 Personal health data may only be processed when one of the following conditions is met:
   (a) The data subject has given explicit, informed consent for the specific processing purpose
   (b) Processing is necessary for the provision of healthcare services under a treatment contract
   (c) Processing is required by law (e.g., mandatory disease reporting)
   (d) Processing is necessary to protect the vital interests of the data subject

1.2 Consent must be freely given, specific, informed, and unambiguous. Blanket consent covering all processing activities is not acceptable.

1.3 Patients must be able to withdraw consent at any time. Withdrawal of consent must be as easy as giving it. When consent is withdrawn, all non-essential processing of that patient's data must cease within 72 hours.

### 2. Data Subject Rights

2.1 **Right of Access (Article 15)**: Patients can request a complete copy of all personal data held about them. The data controller must respond within 30 days. If the request is complex, an extension of up to 60 additional days is permitted with notification to the patient.

2.2 **Right to Rectification (Article 16)**: Patients can request correction of inaccurate personal data. Clinical data (diagnoses, test results) cannot be modified by the patient directly but the patient may add a note contesting the accuracy, which must be displayed alongside the data.

2.3 **Right to Erasure (Article 17)**: Patients can request deletion of their personal data. However, health records required for continuity of care or mandated by regulatory retention periods (minimum 10 years after last treatment) cannot be deleted. The system must clearly inform patients which data can and cannot be erased and why.

2.4 **Right to Data Portability (Article 20)**: Patients can request their data in a structured, commonly used, machine-readable format (HL7 FHIR or CSV). The export must be available within 30 days.

2.5 **Right to Restrict Processing (Article 18)**: Patients can request that their data only be stored but not actively processed. During restriction, only storage and legally required processing may occur.

### 3. Access Controls

3.1 Access to patient data must follow the principle of least privilege. Staff members may only access data that is directly relevant to their role and current duties.

3.2 Clinical staff may access records of patients currently under their care. Access to records of patients not under their care requires a documented justification and supervisor approval.

3.3 Administrative staff may access demographic data (name, address, insurance details) but must not access clinical records (diagnoses, test results, medications) unless explicitly authorized for a specific task.

3.4 Researchers may access de-identified data sets without additional approval. Access to identifiable patient data for research requires Ethics Board approval and patient consent.

3.5 Third-party processors (labs, specialist referrals) may only receive the minimum data necessary for the specific service. Data shared with third parties must be logged, and the data subject must be informed.

3.6 No system user, regardless of role, may access their own health records through staff access channels. Staff members who are also patients must use the patient portal.

### 4. Data Handling Restrictions

4.1 Patient data must not leave the EU/EEA without appropriate safeguards (adequacy decision, SCCs, or BCRs in place).

4.2 Patient data must be encrypted at rest (AES-256 minimum) and in transit (TLS 1.2 minimum).

4.3 Genetic data, biometric data, and mental health records are classified as "special category" and require additional protections: access is restricted to named individuals approved by the DPO, and every access event must trigger a real-time notification to the DPO.

4.4 Automated decision-making that significantly affects a patient (e.g., treatment recommendations, insurance eligibility) must include a mechanism for human review. The patient has the right to request human intervention.

4.5 Data breach notification: In the event of a personal data breach, the supervisory authority must be notified within 72 hours. If the breach poses a high risk to patients, affected patients must be notified without undue delay.

### 5. Audit and Accountability

5.1 All access to patient data must be logged with timestamp, user identity, data accessed, and purpose.

5.2 Audit logs must be immutable and retained for a minimum of 5 years.

5.3 The DPO must conduct a quarterly review of access patterns and flag anomalies.

5.4 Data Protection Impact Assessments (DPIAs) must be completed before introducing any new processing activity involving patient data.
