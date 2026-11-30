-- Actions initiales des types d'armes visibles dans le catalogue MJ du 30 novembre 2026.
-- Les autres entrées gardent leurs réglages actuels. Les choix restent modifiables
-- dans Compendium > Type Arme.
WITH choix(label, actions) AS (
    VALUES
        ('Arbalète', ARRAY['dist']),
        ('Arc', ARRAY['dist']),
        ('Arme à feu', ARRAY['dist']),
        ('Arme d''hast', ARRAY['cac']),
        ('Arme de jet', ARRAY['dist']),
        ('Arme de poing', ARRAY['cac']),
        ('Baguette', ARRAY['mdist']),
        ('Bâton', ARRAY['cac', 'mcac', 'mdist']),
        ('Bouclier', ARRAY['cac']),
        ('Catalyseur', ARRAY['mcac', 'mdist']),
        ('Dague', ARRAY['cac', 'dist']),
        ('Épée à deux mains', ARRAY['cac']),
        ('Épée à une main', ARRAY['cac', 'dist']),
        ('Hache à deux mains', ARRAY['cac']),
        ('Hache à une main', ARRAY['cac', 'dist'])
), catalogue AS (
    SELECT c.valeur
    FROM public.compendium AS c
    WHERE c.cle = 'catalogue'
    FOR UPDATE
), entrees AS (
    SELECT e.key, e.value, choix.actions
    FROM catalogue
    CROSS JOIN LATERAL jsonb_each(catalogue.valeur -> 'listes') AS e
    LEFT JOIN choix ON lower(e.value ->> 'label') = lower(choix.label)
                   AND e.value ->> 'liste' = 'armes'
), contenu AS (
    SELECT jsonb_object_agg(key,
        CASE WHEN actions IS NULL THEN value
             ELSE jsonb_set(value, '{actions}', to_jsonb(actions), true)
        END) AS listes
    FROM entrees
)
UPDATE public.compendium AS c
SET valeur = jsonb_set(c.valeur, '{listes}', contenu.listes, true), maj = now()
FROM contenu
WHERE c.cle = 'catalogue';
