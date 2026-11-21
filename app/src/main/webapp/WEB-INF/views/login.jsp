<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Connexion - Santé</title>
</head>
<body>
    <h1>Connexion</h1>

    <% if (request.getAttribute("error") != null) { %>
        <p style="color: red;">${error[0]}</p>
    <% } %>

    <form action="${pageContext.request.contextPath}/app/login" method="POST">
        <div>
            <label for="email">Email</label>
            <input type="email" id="email" name="email" required>
        </div>

        <div>
            <label for="password">Mot de passe</label>
            <input type="password" id="password" name="password" required>
        </div>

        <button type="submit">Se connecter</button>
    </form>
</body>
</html>
