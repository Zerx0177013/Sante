package health.app.controller;

import java.util.List;

import org.springframework.context.ApplicationContext;

import health.app.dto.MedicamentFormDto;
import health.app.entity.Medicament;
import health.app.service.MedicamentService;
import health.app.util.ConstanteRole;
import roro.annotation.Auth;
import roro.annotation.MonController;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;

@MonController
public class MedicamentController {

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments", method = "GET")
    public ModAndView listerMedicament(ApplicationContext ctx) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);

        ModAndView mod = new ModAndView();
        mod.addValue("medicaments", medicamentService.getAllMedicament());
        mod.setView("listeMedicament");
        return mod;
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/detail", method = "GET")
    public ModAndView detailMedicament(Integer id, ApplicationContext ctx) {
        return detail(ctx, id, null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/ajouter", method = "GET")
    public ModAndView formulaireAjout(ApplicationContext ctx) {
        return formulaire(new MedicamentFormDto(), null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/ajouter", method = "POST")
    public ModAndView ajouterMedicament(MedicamentFormDto form, ApplicationContext ctx) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        Medicament medicament;
        try {
            medicament = medicamentService.creerMedicament(form);
        } catch (IllegalArgumentException e) {
            return formulaire(form, e.getMessage());
        }
        return redirect("/medicaments/detail?id=" + medicament.getId());
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/modifier", method = "GET")
    public ModAndView formulaireModification(Integer id, ApplicationContext ctx) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        Medicament medicament = medicamentService.getMedicamentById(id);
        if (medicament == null) {
            return redirect("/medicaments");
        }
        return formulaire(medicamentService.toFormDto(medicament), null);
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/modifier", method = "POST")
    public ModAndView modifierMedicament(MedicamentFormDto form, ApplicationContext ctx) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        try {
            medicamentService.modifierMedicament(form);
        } catch (IllegalArgumentException e) {
            return formulaire(form, e.getMessage());
        }
        return redirect("/medicaments/detail?id=" + form.getId());
    }

    @Auth(roles = ConstanteRole.MEDECIN)
    @UrlMapping(value = "/medicaments/supprimer", method = "POST")
    public ModAndView supprimerMedicament(Integer id, ApplicationContext ctx) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        try {
            medicamentService.supprimerMedicament(id);
        } catch (IllegalArgumentException e) {
            // encore prescrit : on reste sur la fiche avec le message
            return detail(ctx, id, e.getMessage());
        }
        return redirect("/medicaments");
    }

    private ModAndView detail(ApplicationContext ctx, Integer id, String error) {
        MedicamentService medicamentService = ctx.getBean(MedicamentService.class);
        Medicament medicament = medicamentService.getMedicamentById(id);
        if (medicament == null) {
            return redirect("/medicaments");
        }

        ModAndView mod = new ModAndView();
        mod.addValue("medicament", List.of(medicament));
        mod.addValue("nbPrescriptions", List.of(medicamentService.nombrePrescriptions(id)));
        if (error != null) {
            mod.addValue("error", List.of(error));
        }
        mod.setView("detailMedicament");
        return mod;
    }

    private ModAndView formulaire(MedicamentFormDto form, String error) {
        ModAndView mod = new ModAndView();
        mod.addValue("form", List.of(form));
        if (error != null) {
            mod.addValue("error", List.of(error));
        }
        mod.setView("formMedicament");
        return mod;
    }

    private ModAndView redirect(String url) {
        ModAndView mod = new ModAndView();
        mod.addValue("url", List.of(url));
        mod.setView("redirect");
        return mod;
    }
}
