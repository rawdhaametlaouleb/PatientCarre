package com.age.patient;

import org.springframework.web.bind.annotation.*;
import java.util.List;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;

@RestController
@RequestMapping("/api/appointments")
@CrossOrigin(origins = "*")
@SecurityRequirement(name = "bearerAuth")
public class AppointmentController {

    private final AppointmentRepository appointmentRepository;

    public AppointmentController(AppointmentRepository appointmentRepository) {
        this.appointmentRepository = appointmentRepository;
    }

    // Afficher tous les rendez-vous
    @GetMapping
    public List<Appointment> getAllAppointments() {
        return appointmentRepository.findAll();
    }

    // Ajouter un rendez-vous
    @PostMapping
    public Appointment addAppointment(@RequestBody Appointment appointment) {
        return appointmentRepository.save(appointment);
    }

    // Modifier un rendez-vous
    @PutMapping("/{id}")
    public Appointment updateAppointment(@PathVariable String id,
                                         @RequestBody Appointment appointment) {
        appointment.setId(id);
        return appointmentRepository.save(appointment);
    }

    // Supprimer un rendez-vous
    @DeleteMapping("/{id}")
    public void deleteAppointment(@PathVariable String id) {
        appointmentRepository.deleteById(id);
    }
}