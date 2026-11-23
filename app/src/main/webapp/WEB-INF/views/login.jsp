<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/views/includes/esc.jspf" %>
<%
    boolean hasError = request.getAttribute("error") != null;
    String emailSaisi = request.getParameter("email");
%>
<jsp:include page="/WEB-INF/views/includes/header.jsp">
    <jsp:param name="titre" value="Connexion" />
</jsp:include>

<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/login.css">

<div class="acces">
    <section class="blouse tissu">
        <div>
            <p class="marque">Sanatio</p>
            <p class="blouse-texte">Gestion des données biométriques des patients.</p>
        </div>

        <svg class="trace" viewBox="0 0 600 80" aria-hidden="true" focusable="false">
            <path d="M0 50 H170 q10 -10 20 0 H222 l8 6 l12 -52 l12 70 l8 -24 H300 q18 -20 36 0 H600" />
        </svg>
    </section>

    <div class="volet">
        <form class="formulaire<%= hasError ? " en-erreur" : "" %>"
              action="${pageContext.request.contextPath}/login" method="POST">
            <h1>Connexion</h1>
            <p class="consigne">Utilisez l’email et le mot de passe de votre compte.</p>

            <% if (hasError) { %>
                <p class="alerte" role="alert" id="erreur-login">
                    <svg width="18" height="18" viewBox="0 0 18 18" aria-hidden="true">
                        <circle cx="9" cy="9" r="8" fill="none" stroke="currentColor" stroke-width="2"/>
                        <rect x="8" y="4" width="2" height="6" fill="currentColor"/>
                        <rect x="8" y="12" width="2" height="2" fill="currentColor"/>
                    </svg>
                    <span>${error[0]}</span>
                </p>
            <% } %>

            <div class="champ">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" required
                       autocomplete="username" inputmode="email" spellcheck="false"
                       value="<%= esc(emailSaisi) %>"
                       <%= hasError ? "aria-describedby=\"erreur-login\" aria-invalid=\"true\"" : "autofocus" %>>
            </div>

            <div class="champ">
                <label for="password">Mot de passe</label>
                <div class="saisie">
                    <input type="password" id="password" name="password" class="avec-bouton" required
                           autocomplete="current-password"
                           <%= hasError ? "aria-describedby=\"erreur-login\" aria-invalid=\"true\" autofocus" : "" %>>
                    <button type="button" class="btn-lien afficher" aria-controls="password">Afficher</button>
                </div>
            </div>

            <button type="submit" class="btn btn-principal btn-large">Se connecter</button>

            <p class="aide">Pas encore de compte ? Votre médecin crée votre accès patient depuis le cabinet.</p>
        </form>
    </div>
</div>

<jsp:include page="/WEB-INF/views/includes/footer.jsp" />
