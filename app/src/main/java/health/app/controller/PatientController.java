package health.app.controller;

import java.util.List;

import org.springframework.context.ApplicationContext;

import health.app.dto.PatientFormDto;
import health.app.entity.Patient;
import health.app.service.PatientService;
import health.app.util.CdnConfig;
import health.app.util.ConstanteRole;
import health.app.util.MessageHandler;
import roro.annotation.Auth;
import roro.annotation.MonController;
import roro.annotation.Rest;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;

@MonController
public class PatientController {

    @Rest
    @UrlMapping(value = "/api/patients", method = "GET")
    public List<Patient> getAll(ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        List<Patient> liste = patientService.getAllPatient();
        return liste;
    }

    @Rest
    @UrlMapping(value = "/api/patient", method = "GET")
    public Patient findById(Integer id, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        Patient patient = patientService.getPatientById(id);
        if (patient != null) {
            patient.setQrcodeUrl(ctx.getBean(CdnConfig.class).urlQrCode(patient.getId()));
        }
        return patient;
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients", method = "GET")
    public ModAndView listerPatient(ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);

        ModAndView mod = new ModAndView();
        mod.addValue("patients", patientService.getAllPatient());
        mod.setView("listePatient");
        return mod;
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/detail", method = "GET")
    public ModAndView detailPatient(Integer id, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        Patient patient = patientService.getPatientById(id);
        if (patient == null) {
            return redirect("/patients");
        }

        ModAndView mod = new ModAndView();
        mod.addValue("patient", List.of(patient));
        mod.addValue("qrcodeUrl", List.of(ctx.getBean(CdnConfig.class).urlQrCode(patient.getId())));
        mod.setView("detailPatient");
        return mod;
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/ajouter", method = "GET")
    public ModAndView formulaireAjout(ApplicationContext ctx) {
        return formulaire(ctx, new PatientFormDto(), null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/ajouter", method = "POST")
    public ModAndView ajouterPatient(PatientFormDto form, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        MessageHandler messageHandler = ctx.getBean(MessageHandler.class);

        try {
            Patient patient = patientService.creerPatient(form);
            messageHandler.envoyerMessage("patients",
                    String.valueOf(patient.getId()));
        } catch (IllegalArgumentException e) {
            form.setMotDePasse(null);
            return formulaire(ctx, form, e.getMessage());
        }
        return redirect("/patients");
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/modifier", method = "GET")
    public ModAndView formulaireModification(Integer id, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        Patient patient = patientService.getPatientById(id);
        if (patient == null) {
            return redirect("/patients");
        }
        return formulaire(ctx, patientService.toFormDto(patient), null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/modifier", method = "POST")
    public ModAndView modifierPatient(PatientFormDto form, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        try {
            patientService.modifierPatient(form);
        } catch (IllegalArgumentException e) {
            form.setMotDePasse(null);
            return formulaire(ctx, form, e.getMessage());
        }
        return redirect("/patients");
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/patients/supprimer", method = "POST")
    public ModAndView supprimerPatient(Integer id, ApplicationContext ctx) {
        PatientService patientService = ctx.getBean(PatientService.class);
        try {
            patientService.supprimerPatient(id);
        } catch (IllegalArgumentException e) {
            // already deleted: just go back to the list
        }
        return redirect("/patients");
    }

    private ModAndView formulaire(ApplicationContext ctx, PatientFormDto form, String error) {
        PatientService patientService = ctx.getBean(PatientService.class);

        ModAndView mod = new ModAndView();
        mod.addValue("form", List.of(form));
        mod.addValue("sexes", patientService.getAllSexe());
        if (error != null) {
            mod.addValue("error", List.of(error));
        }
        mod.setView("formPatient");
        return mod;
    }

    private ModAndView redirect(String url) {
        ModAndView mod = new ModAndView();
        mod.addValue("url", List.of(url));
        mod.setView("redirect");
        return mod;
    }
}
