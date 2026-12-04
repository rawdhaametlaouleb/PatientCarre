package com.age.patient;

public class Appointment {

    private String id;
    private String patientId;
    private String doctorId;
    private String date;
    private String heure;
    private String motif;

    public Appointment() {
    }

    public Appointment(String id, String patientId, String doctorId,
                       String date, String heure, String motif) {
        this.id = id;
        this.patientId = patientId;
        this.doctorId = doctorId;
        this.date = date;
        this.heure = heure;
        this.motif = motif;
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getPatientId() { return patientId; }
    public void setPatientId(String patientId) {
        this.patientId = patientId;
    }

    public String getDoctorId() { return doctorId; }
    public void setDoctorId(String doctorId) {
        this.doctorId = doctorId;
    }

    public String getDate() { return date; }
    public void setDate(String date) { this.date = date; }

    public String getHeure() { return heure; }
    public void setHeure(String heure) { this.heure = heure; }

    public String getMotif() { return motif; }
    public void setMotif(String motif) { this.motif = motif; }
}