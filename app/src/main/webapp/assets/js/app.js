// Comportements communs à toutes les pages
(function () {
    // Bouton "Afficher / Masquer" d'un champ mot de passe :
    // <button type="button" class="afficher" aria-controls="idDuChamp">Afficher</button>
    document.querySelectorAll('.afficher[aria-controls]').forEach(function (bouton) {
        var champ = document.getElementById(bouton.getAttribute('aria-controls'));
        if (!champ) return;
        bouton.setAttribute('aria-pressed', 'false');
        bouton.addEventListener('click', function () {
            var visible = champ.type === 'text';
            champ.type = visible ? 'password' : 'text';
            bouton.textContent = visible ? 'Afficher' : 'Masquer';
            bouton.setAttribute('aria-pressed', String(!visible));
            champ.focus();
        });
    });

    // Demande de confirmation avant d'envoyer un formulaire :
    // <form data-confirmer="Supprimer ce patient ?">
    document.querySelectorAll('form[data-confirmer]').forEach(function (form) {
        form.addEventListener('submit', function (e) {
            if (!window.confirm(form.getAttribute('data-confirmer'))) e.preventDefault();
        });
    });
})();
