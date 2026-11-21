package health.app.controller;

import java.util.List;

import org.springframework.context.ApplicationContext;

import health.app.entity.Utilisateur;
import health.app.service.UtilisateurService;
import roro.annotation.MonController;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;
import roro.util.MySession;

@MonController
public class UtilisateurController {

    @UrlMapping(value = "/home", method = "GET")
    public ModAndView chargerInformation(MySession session, ApplicationContext ctx) {
        ModAndView modAndView = new ModAndView();

        String email = (String) session.getAttribute("user-mail");
        if (email == null) {
            modAndView.setView("login");
            return modAndView;
        }

        UtilisateurService utilisateurService = ctx.getBean(UtilisateurService.class);
        Utilisateur utilisateur = utilisateurService.getUtilisateurByEmail(email);
        if (utilisateur == null) {
            session.destroy();
            modAndView.setView("login");
            return modAndView;
        }

        modAndView.addValue("utilisateur", List.of(utilisateur));
        modAndView.setView("home");
        return modAndView;
    }
}
