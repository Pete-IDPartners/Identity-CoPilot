package healthcare.records

import future.keywords.if
import future.keywords.in

# Default deny all access
default allow := false

# Patients can view their own medical records
allow if {
    input.action == "read"
    input.resource.type == "medical_record"
    input.resource.patient_id == input.subject.patient_id
}

# Patients can update their contact information
allow if {
    input.action == "update"
    input.resource.type == "patient_profile"
    input.resource.patient_id == input.subject.patient_id
    input.resource.field in ["phone", "email", "address"]
}

# Treating physicians can view records of their patients
allow if {
    input.action == "read"
    input.resource.type == "medical_record"
    input.subject.role == "physician"
    input.resource.patient_id in input.subject.assigned_patients
}

# Treating physicians can create and update medical records for their patients
allow if {
    input.action in ["create", "update"]
    input.resource.type == "medical_record"
    input.subject.role == "physician"
    input.resource.patient_id in input.subject.assigned_patients
}

# Nurses can view records for patients in their assigned ward
allow if {
    input.action == "read"
    input.resource.type == "medical_record"
    input.subject.role == "nurse"
    input.resource.ward == input.subject.assigned_ward
}

# Nurses cannot view psychiatric or substance abuse records
deny if {
    input.subject.role == "nurse"
    input.resource.type == "medical_record"
    input.resource.category in ["psychiatric", "substance_abuse"]
}

# Lab technicians can view and update lab results only
allow if {
    input.action in ["read", "update"]
    input.resource.type == "lab_result"
    input.subject.role == "lab_technician"
}

# Pharmacists can view medication records and allergies
allow if {
    input.action == "read"
    input.resource.type in ["medication_record", "allergy_record"]
    input.subject.role == "pharmacist"
}

# Hospital administrators can view any record for audit purposes
allow if {
    input.action == "read"
    input.subject.role == "hospital_admin"
    input.context.purpose == "audit"
}

# Emergency override - any physician can access any record in emergency
allow if {
    input.subject.role == "physician"
    input.context.emergency == true
    input.action == "read"
}

# Records of deceased patients require additional authorization
deny if {
    input.resource.patient_status == "deceased"
    not input.context.deceased_access_approved
}

# Restrict access to VIP patient records
deny if {
    input.resource.vip == true
    not input.subject.vip_clearance == true
}

# Block access outside of hospital network unless VPN connected
deny if {
    not input.context.network in ["hospital_lan", "hospital_vpn"]
}
