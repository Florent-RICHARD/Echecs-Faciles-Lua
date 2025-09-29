local Plateau = {}
Plateau.lignes = 8
Plateau.colonnes = 8
Plateau.couleurBlanc = {1, 1, 1}
Plateau.couleurNoir = {0, 0.6, 0.6}
Plateau.tailleCase = 0
Plateau.matrice = {}

function Plateau.init()
    Plateau.tailleCase = love.graphics.getHeight() / Plateau.lignes

    Plateau.matrice = {
        {"t", "c", "f", "d", "r", "f", "c", "t"},
        {"p", "p", "p", "p", "p", "p", "p", "p"},
        {" ", " ", " ", " ", " ", " ", " ", " "},
        {" ", " ", " ", " ", " ", " ", " ", " "},
        {" ", " ", " ", " ", " ", " ", " ", " "},
        {" ", " ", " ", " ", " ", " ", " ", " "},
        {"P", "P", "P", "P", "P", "P", "P", "P"},
        {"T", "C", "F", "D", "R", "F", "C", "T"}
    }
end

return Plateau
