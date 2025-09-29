-- Débogueur Visual Studio Code tomblind.local-lua-debugger-vscode
if pcall(require, "lldebugger") then
    require("lldebugger").start()
end

-- Cette ligne permet d'afficher des traces dans la console pendant l'éxécution
io.stdout:setvbuf("no")

-- Désactive le lissage en cas de scale
love.graphics.setDefaultFilter("nearest")

local Plateau = require("plateau")
local Kaspatrov = require("kaspatrov")

local images = {
    ["p"] = love.graphics.newImage("images/pion_noir.png"),
    ["t"] = love.graphics.newImage("images/tour_noir.png"),
    ["c"] = love.graphics.newImage("images/cavalier_noir.png"),
    ["f"] = love.graphics.newImage("images/fou_noir.png"),
    ["d"] = love.graphics.newImage("images/reine_noir.png"),
    ["r"] = love.graphics.newImage("images/roi_noir.png"),
    ["P"] = love.graphics.newImage("images/pion_blanc.png"),
    ["T"] = love.graphics.newImage("images/tour_blanc.png"),
    ["C"] = love.graphics.newImage("images/cavalier_blanc.png"),
    ["F"] = love.graphics.newImage("images/fou_blanc.png"),
    ["D"] = love.graphics.newImage("images/reine_blanc.png"),
    ["R"] = love.graphics.newImage("images/roi_blanc.png")
}

local infoMouvement = {}
infoMouvement.ligneSelectionnee = 0
infoMouvement.colonneSelectionnee = 0
infoMouvement.coupsPossibles = {}

function love.load()
    love.window.setTitle("Les échecs faciles !")
    --change de police de caractères
    local font = love.graphics.newFont("PixelMaster.ttf", 25)
    love.graphics.setFont(font)
    Plateau.init()
end

function love.update(dt)
end

function love.draw()
    -- Affichage des cases de l'échiquier
    local estBlanc = true
    for ligne = 1, Plateau.lignes do
        for colonne = 1, Plateau.colonnes do
            if estBlanc then
                love.graphics.setColor(Plateau.couleurBlanc)
            else
                love.graphics.setColor(Plateau.couleurNoir)
            end
            if ligne == infoMouvement.ligneSelectionnee and colonne == infoMouvement.colonneSelectionnee then
                love.graphics.setColor(0.7, 0.8, 0.2)
            end
            love.graphics.rectangle(
                "fill",
                (colonne - 1) * Plateau.tailleCase,
                (ligne - 1) * Plateau.tailleCase,
                Plateau.tailleCase,
                Plateau.tailleCase
            )
            estBlanc = not estBlanc
        end
        estBlanc = not estBlanc
    end

    love.graphics.setColor(1, 1, 1)

    --Affichage des pièces
    for ligne = 1, Plateau.lignes do
        for colonne = 1, Plateau.colonnes do
            local piece = Plateau.matrice[ligne][colonne]
            if piece ~= " " then
                love.graphics.draw(
                    images[piece],
                    (colonne - 1) * Plateau.tailleCase + Plateau.tailleCase / 2,
                    (ligne - 1) * Plateau.tailleCase + Plateau.tailleCase / 2,
                    0,
                    1,
                    1,
                    images[piece]:getWidth() / 2,
                    images[piece]:getHeight() / 2
                )
            end
        end
    end

    -- Affiche le coups possible
    for n, coup in ipairs(infoMouvement.coupsPossibles) do
        local ligne = coup[1]
        local colonne = coup[2]
        love.graphics.setColor(0.7, 0.8, 0.2, 0.5)
        love.graphics.circle(
            "fill",
            (colonne - 1) * Plateau.tailleCase + Plateau.tailleCase / 2,
            (ligne - 1) * Plateau.tailleCase + Plateau.tailleCase / 2,
            Plateau.tailleCase / 4
        )
        love.graphics.setColor(1, 1, 1, 1)
    end

    --Affiche les infos de la partie
    local indicateur = ""

    if Kaspatrov.joueurActuel == "blanc" then
        indicateur = "##"
    end
    love.graphics.print(
        "BLANC [" .. Kaspatrov.typeJoueur["blanc"] .. "] " .. indicateur,
        Plateau.colonnes * Plateau.tailleCase + 5,
        5
    )

    indicateur = ""
    if Kaspatrov.joueurActuel == "noir" then
        indicateur = "##"
    end
    love.graphics.print(
        "NOIR [" .. Kaspatrov.typeJoueur["noir"] .. "] " .. indicateur,
        Plateau.colonnes * Plateau.tailleCase + 5,
        5 + 20
    )
end

function love.keypressed(key)
end

function love.mousepressed(x, y, boutton)
    local colonne = math.floor(x / Plateau.tailleCase) + 1
    local ligne = math.floor(y / Plateau.tailleCase) + 1
    if ligne >= 1 and ligne <= Plateau.lignes and colonne >= 1 and colonne <= Plateau.colonnes then
        local piece = Plateau.matrice[ligne][colonne]

        local clicValide = true

        --si aucune piece n'est sur la case
        if piece == " " then
            clicValide = false
        end

        --si le joueur actuel est le blanc, la piece est elle blanche ?
        if string.upper(piece) == piece and Kaspatrov.joueurActuel == "noir" then
            clicValide = false
        end

        --si le joueur actuel est le noir, la piece est elle noire ?
        if string.lower(piece) == piece and Kaspatrov.joueurActuel == "blanc" then
            clicValide = false
        end

        if clicValide then
            infoMouvement.colonneSelectionnee = colonne
            infoMouvement.ligneSelectionnee = ligne
            print("Selection de " .. infoMouvement.colonneSelectionnee .. "," .. infoMouvement.ligneSelectionnee)
            infoMouvement.coupsPossibles = Kaspatrov.coupsPossibles(ligne, colonne)
            print("Nombre de coups possibles : " .. #infoMouvement.coupsPossibles)
        else
            -- Recherche si la case sélectionnée est dans la liste de coups possibles
            for _, coup in ipairs(infoMouvement.coupsPossibles) do
                if coup[1] == ligne and coup[2] == colonne then
                    -- Appliquer le coups
                    Kaspatrov.appliquerCoup(
                        infoMouvement.ligneSelectionnee,
                        infoMouvement.colonneSelectionnee,
                        ligne,
                        colonne
                    )
                    -- Changer de joueurs
                    Kaspatrov.changerJoueur()
                    -- Reset des valeurs
                    infoMouvement.ligneSelectionnee = 0
                    infoMouvement.colonneSelectionnee = 0
                    infoMouvement.coupsPossibles = {}
                    if Kaspatrov.typeJoueur[Kaspatrov.joueurActuel] == "IA" then
                        Kaspatrov.jouerIAMoinsBete()
                        Kaspatrov.changerJoueur()
                    end
                    break
                end
            end
        end
    end
end
