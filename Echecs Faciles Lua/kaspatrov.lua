local Kaspatrov = {}

local Plateau = require("plateau")

Kaspatrov.joueurActuel = "blanc"

Kaspatrov.typeJoueur = {}
Kaspatrov.typeJoueur["blanc"] = "humain"
Kaspatrov.typeJoueur["noir"] = "IA"

-- Vérifie la couleur de la pièce
function Kaspatrov.couleur(piece)
    if piece == " " then
        return ""
    elseif string.upper(piece) == piece then
        return "blanc"
    else
        return "noir"
    end
end

function Kaspatrov.estDansPlateau(ligne, colonne)
    if ligne >= 1 and ligne <= Plateau.lignes and colonne >= 1 and colonne <= Plateau.colonnes then
        return true
    else
        return false
    end
end

function Kaspatrov.caseLibreOuAdverse(ligne, colonne, couleur)
    local piece = Plateau.matrice[ligne][colonne]
    local pieceCouleur = Kaspatrov.couleur(piece)

    if piece == " " or pieceCouleur ~= couleur then
        return true
    else
        return false
    end
end

function Kaspatrov.appliquerCoup(ligneDepart, colonneDepart, ligneArrivee, colonneArrivee)
    local piece = Plateau.matrice[ligneDepart][colonneDepart]
    local pieceAdverse = Plateau.matrice[ligneArrivee][colonneArrivee]
    Plateau.matrice[ligneArrivee][colonneArrivee] = piece
    Plateau.matrice[ligneDepart][colonneDepart] = " "
end

function Kaspatrov.jouerIABete()
    local tousLesCoups = Kaspatrov.tousLesCoupsPossibles(Kaspatrov.joueurActuel)
    local rnd = math.random(1, #tousLesCoups)
    local coup = tousLesCoups[rnd]
    Kaspatrov.appliquerCoup(coup[1], coup[2], coup[3], coup[4])
end

function Kaspatrov.jouerIAMoinsBete()
    local tousLesCoups = Kaspatrov.tousLesCoupsPossibles(Kaspatrov.joueurActuel)
    local coupChoisi = nil

    -- On cherche un coup qui prend une pièce
    for _, coup in ipairs(tousLesCoups) do
        local piece = Plateau.matrice[coup[3]][coup[4]]
        if piece ~= " " then
            coupChoisi = coup
            break
        end
    end

    if coupChoisi == nil then
        local rnd = math.random(1, #tousLesCoups)
        coupChoisi = tousLesCoups[rnd]
    end

    Kaspatrov.appliquerCoup(coupChoisi[1], coupChoisi[2], coupChoisi[3], coupChoisi[4])
end

function Kaspatrov.changerJoueur()
    if Kaspatrov.joueurActuel == "blanc" then
        Kaspatrov.joueurActuel = "noir"
    else
        Kaspatrov.joueurActuel = "blanc"
    end
end

function Kaspatrov.mouvementsPion(ligne, colonne, couleur)
    local direction = 0

    if couleur == "noir" then
        direction = 1
    else
        direction = -1
    end

    local coups = {}

    local l1 = ligne + direction
    local l2 = ligne + (2 * direction)

    -- Avancer d'une case
    if Kaspatrov.estDansPlateau(l1, colonne) and Plateau.matrice[l1][colonne] == " " then
        table.insert(coups, {l1, colonne})
    end

    -- Avancer de deux cases
    -- Condition 1 : Le pion est sur sa case de depart (2 pour le blanc, 7 pourle noir)
    -- Conditon 2 : les deux cases devant lui sont vides
    local estSurCaseDepart = false
    local caseIntermediaireVide = false

    if (couleur == "noir" and ligne == 2) or (couleur == "blanc" and ligne == 7) then
        estSurCaseDepart = true
        if Plateau.matrice[l1][colonne] == " " then
            caseIntermediaireVide = true
        end
    end

    if estSurCaseDepart and caseIntermediaireVide then
        -- Conditon 3 : La case d'arrivée est vide
        if Plateau.matrice[l2][colonne] == " " then
            table.insert(coups, {l2, colonne})
        end
    end

    -- Capturer une pièce en diagonale
    -- Condition 1 : La case est dans le plateau
    -- Condition 2 : La case contient une piece adverse

    -- 1) A gauche
    if Kaspatrov.estDansPlateau(l1, colonne - 1) then
        local piece = Plateau.matrice[l1][colonne - 1]
        if piece ~= " " and Kaspatrov.couleur(piece) ~= couleur then
            table.insert(coups, {l1, colonne - 1})
        end
    end

    -- 1) A droite
    if Kaspatrov.estDansPlateau(l1, colonne + 1) then
        local piece = Plateau.matrice[l1][colonne + 1]
        if piece ~= " " and Kaspatrov.couleur(piece) ~= couleur then
            table.insert(coups, {l1, colonne + 1})
        end
    end

    return coups
end

function Kaspatrov.mouvementsCavalier(ligne, colonne, couleur)
    local coups = {}

    local deplacements = {
        {2, 1},
        {2, -1},
        {-2, 1},
        {-2, -1},
        {1, 2},
        {1, -2},
        {-1, 2},
        {-1, -2}
    }

    for _, deplacement in ipairs(deplacements) do
        local c = colonne + deplacement[1]
        local l = ligne + deplacement[2]

        if Kaspatrov.estDansPlateau(l, c) and Kaspatrov.caseLibreOuAdverse(l, c, couleur) then
            table.insert(coups, {l, c})
        end
    end

    return coups
end

function Kaspatrov.mouvementsTour(ligne, colonne, couleur)
    local coups = {}

    coups = Kaspatrov.mouvementEnLigneDroite(ligne, colonne, couleur)

    return coups
end

function Kaspatrov.mouvementsDame(ligne, colonne, couleur)
    local coups = {}

    coupsEnLigneDroite = Kaspatrov.mouvementEnLigneDroite(ligne, colonne, couleur)
    coupsEnDiagonale = Kaspatrov.mouvementEnDiagonale(ligne, colonne, couleur)

    for _, coup in ipairs(coupsEnLigneDroite) do
        table.insert(coups, coup)
    end

    for _, coup in ipairs(coupsEnDiagonale) do
        table.insert(coups, coup)
    end

    return coups
end

function Kaspatrov.mouvementsFou(ligne, colonne, couleur)
    local coups = {}

    coups = Kaspatrov.mouvementEnDiagonale(ligne, colonne, couleur)

    return coups
end

function Kaspatrov.mouvementsRoi(ligne, colonne, couleur)
    local coups = {}

    local deplacements = {
        {1, 1},
        {1, -1},
        {-1, 1},
        {-1, -1},
        {1, 0},
        {0, -1},
        {-1, 0},
        {0, 1}
    }

    for _, deplacement in ipairs(deplacements) do
        local c = colonne + deplacement[1]
        local l = ligne + deplacement[2]

        if Kaspatrov.estDansPlateau(l, c) and Kaspatrov.caseLibreOuAdverse(l, c, couleur) then
            table.insert(coups, {l, c})
        end
    end

    return coups
end

function Kaspatrov.mouvementEnLigneDroite(ligne, colonne, couleur)
    local coups = {}

    local directions = {
        {vertical = 1, horizontal = 0}, -- Bas
        {vertical = -1, horizontal = 0}, -- Haut
        {vertical = 0, horizontal = 1}, -- Droite
        {vertical = 0, horizontal = -1} -- Gauche
    }

    for _, direction in ipairs(directions) do
        local l = ligne
        local c = colonne
        local avance = true
        while avance do
            l = l + direction.vertical
            c = c + direction.horizontal
            if Kaspatrov.estDansPlateau(l, c) == false then
                avance = false
            elseif Plateau.matrice[l][c] == " " then
                table.insert(coups, {l, c})
            elseif Kaspatrov.caseLibreOuAdverse(l, c, couleur) then
                table.insert(coups, {l, c})
                avance = false
            else
                avance = false
            end
        end
    end

    return coups
end

function Kaspatrov.mouvementEnDiagonale(ligne, colonne, couleur)
    local coups = {}

    local directions = {
        {vertical = 1, horizontal = 1}, -- Bas Droite
        {vertical = 1, horizontal = -1}, -- Bas Gauche
        {vertical = -1, horizontal = 1}, -- Haut Droite
        {vertical = -1, horizontal = -1} -- Haut Gauche
    }

    for _, direction in ipairs(directions) do
        local l = ligne
        local c = colonne
        local avance = true
        while avance do
            l = l + direction.vertical
            c = c + direction.horizontal
            if Kaspatrov.estDansPlateau(l, c) == false then
                avance = false
            elseif Plateau.matrice[l][c] == " " then
                table.insert(coups, {l, c})
            elseif Kaspatrov.caseLibreOuAdverse(l, c, couleur) then
                table.insert(coups, {l, c})
                avance = false
            else
                avance = false
            end
        end
    end

    return coups
end

function Kaspatrov.coupsPossibles(ligne, colonne)
    -- Liste de coup : (ligne, colonne)
    local coups = {}

    local piece = Plateau.matrice[ligne][colonne]
    -- pas de piece, on sort
    if piece == " " then
        return {}
    end

    local couleur = Kaspatrov.couleur(piece)

    if string.lower(piece) == "p" then
        coups = Kaspatrov.mouvementsPion(ligne, colonne, couleur)
    elseif string.lower(piece) == "c" then
        coups = Kaspatrov.mouvementsCavalier(ligne, colonne, couleur)
    elseif string.lower(piece) == "t" then
        coups = Kaspatrov.mouvementsTour(ligne, colonne, couleur)
    elseif string.lower(piece) == "d" then
        coups = Kaspatrov.mouvementsDame(ligne, colonne, couleur)
    elseif string.lower(piece) == "f" then
        coups = Kaspatrov.mouvementsFou(ligne, colonne, couleur)
    elseif string.lower(piece) == "r" then
        coups = Kaspatrov.mouvementsRoi(ligne, colonne, couleur)
    end

    return coups
end

function Kaspatrov.tousLesCoupsPossibles(couleur)
    local coupsPossibles = {}

    -- Parcours toutes les pièces du joueur "couleur"
    for ligne = 1, Plateau.lignes do
        for colonne = 1, Plateau.colonnes do
            local piece = Plateau.matrice[ligne][colonne]
            local pieceCouleur = Kaspatrov.couleur(piece)

            if piece ~= " " and pieceCouleur == couleur then
                local coups = Kaspatrov.coupsPossibles(ligne, colonne)
                for _, coup in ipairs(coups) do
                    table.insert(coupsPossibles, {ligne, colonne, coup[1], coup[2]})
                end
            end
        end
    end

    return coupsPossibles
end

return Kaspatrov
