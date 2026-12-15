package health.app.controller;

import java.util.List;

import org.springframework.context.ApplicationContext;

import health.app.dto.ConsultationDetailDto;
import health.app.dto.ConsultationFormDto;
import health.app.entity.ConsultationMere;
import health.app.entity.Patient;
import health.app.service.ConsultationService;
import health.app.service.EtablissementService;
import health.app.service.MedicamentService;
import health.app.service.ParametreService;
import health.app.service.PatientService;
import health.app.util.ConstanteRole;
import roro.annotation.Auth;
import roro.annotation.MonController;
import roro.annotation.Rest;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;
import roro.util.MySession;

@MonController
public class ConsultationController {

    @Rest
    @UrlMapping(value = "/api/consultation", method = "GET")
    public ConsultationDetailDto getConsultation(Integer id, ApplicationContext ctx) {
        ConsultationService consultationService = ctx.getBean(ConsultationService.class);
        return consultationService.getConsultationDetailById(id);
    }

    @Rest
    @UrlMapping(value = "/api/patient/consultations", method = "GET")
    public List<ConsultationMere> getConsultations(Integer id, ApplicationContext ctx) {

        ConsultationService consultationService = ctx.getBean(ConsultationService.class);
        PatientService patientService = ctx.getBean(PatientService.class);
        Patient patient = patientService.getPatientById(id);
        return consultationService.getConsultations(patient);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/consultation/form", method = "GET")
    public ModAndView showConsultationForm(ApplicationContext ctx) {
        return formulaire(ctx, null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/consultation/form", method = "POST")
    public ModAndView ajouterConsultation(ConsultationFormDto form, MySession session, ApplicationContext ctx) {
        ConsultationService consultationService = ctx.getBean(ConsultationService.class);
        String emailMedecin = (String) session.getAttribute("user");

        try {
            consultationService.creerConsultation(form, emailMedecin);
        } catch (IllegalArgumentException | IllegalStateException e) {
            return formulaire(ctx, e.getMessage());
        }
        return redirect("/patients/detail?id=" + form.getIdPatient());
    }

    private ModAndView formulaire(ApplicationContext ctx, String error) {
        ModAndView modAndView = new ModAndView();
        modAndView.setView("consultationForm");

        ParametreService parametreService = ctx.getBean(ParametreService.class);
        modAndView.addValue("parametres", parametreService.getAllParametre());

        PatientService patientService = ctx.getBean(PatientService.class);
        modAndView.addValue("patients", patientService.getAllPatient());

        EtablissementService etablissementService = ctx.getBean(EtablissementService.class);
        modAndView.addValue("etablissements", etablissementService.getAllEtablissement());

        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        modAndView.addValue("medicaments", medicamentService.getAllMedicament());

        if (error != null) {
            modAndView.addValue("error", List.of(error));
        }
        return modAndView;
    }

    private ModAndView redirect(String url) {
        ModAndView modAndView = new ModAndView();
        modAndView.addValue("url", List.of(url));
        modAndView.setView("redirect");
        return modAndView;
    }
}
