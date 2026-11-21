package health.app.controller;

import java.util.List;

import org.springframework.context.ApplicationContext;

import health.app.dto.LoginFormDto;
import health.app.entity.Utilisateur;
import health.app.service.AuthService;
import health.app.service.UtilisateurService;
import roro.annotation.MonController;
import roro.annotation.UrlMapping;
import roro.util.ModAndView;
import roro.util.MySession;

@MonController
public class AuthController {

    @UrlMapping(value = "/login", method = "GET")
    public ModAndView loginPage() {
        ModAndView modAndView = new ModAndView();
        modAndView.setView("login");
        return modAndView;
    }

    @UrlMapping(value = "/login", method = "POST")
    public ModAndView login(LoginFormDto form, MySession session, ApplicationContext ctx) {
        ModAndView modAndView = new ModAndView();
        UtilisateurService utilisateurService = ctx.getBean(UtilisateurService.class);
        AuthService authService = ctx.getBean(AuthService.class);
        
        if (!authService.auth(form)) {
            modAndView.addValue("error", List.of("Email ou mot de passe incorrect"));
            modAndView.setView("login");
        } else {
            Utilisateur utilisateur = utilisateurService.getUtilisateurByEmail(form.getEmail());
            session.setAttribute("user-mail", form.getEmail());
            session.setAttribute("user-role", utilisateur.getRole());
            modAndView.setView("redirectHome");   // → GET /app/home → UtilisateurController.chargerInformation()
        }
        return modAndView;
    }

    @UrlMapping(value = "/logout", method = "GET")
    public ModAndView logout(MySession session) {
        ModAndView modAndView = new ModAndView();
        session.destroy();
        modAndView.setView("login");
        return modAndView;
    }

}
