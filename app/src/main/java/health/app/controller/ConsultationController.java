package health.app.controller;

import org.springframework.context.ApplicationContext;

import health.app.service.EtablissementService;
import health.app.service.MedicamentService;
import health.app.service.ParametreService;
import health.app.service.PatientService;
import health.app.util.ConstanteRole;
import roro.annotation.Auth;
import roro.annotation.MonController;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;

@MonController
public class ConsultationController {

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/consultation/form", method = "GET")
    public ModAndView showConsultationForm(ApplicationContext ctx) {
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

        return modAndView;
    }

    

}
