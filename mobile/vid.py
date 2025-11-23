import cv2
import time
import sys
from datetime import datetime

# --- Configuration des Mots et Durées ---
# Définir la séquence et la durée de chaque mot en secondes
WORD_SEQUENCE = [
    ("I", 2.0),
    ("WANT", 2.0),
    ("COFFEE", 2.0)
]
TOTAL_DURATION = sum(duration for _, duration in WORD_SEQUENCE)

# Phone camera resolution (9:16 aspect ratio, portrait mode)
PHONE_WIDTH = 720
PHONE_HEIGHT = 1280

def run_timed_webcam_display():
    """
    Démarre la webcam, affiche une séquence de mots basée sur le temps écoulé,
    et accumule les mots dans une phrase. Enregistre la vidéo au format téléphone.
    """
    
    # Initialisation de la capture vidéo (caméra 0)
    cap = cv2.VideoCapture(0)
    if not cap.isOpened():
        print("Erreur: Impossible d'ouvrir la caméra (Webcam non trouvée ou indisponible).")
        sys.exit(1)

    # Générer un nom de fichier avec timestamp
    timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
    output_filename = f"sign_language_demo_{timestamp}.mp4"
    
    # Configurer l'enregistrement vidéo au format téléphone (portrait)
    fourcc = cv2.VideoWriter_fourcc(*'mp4v')
    out = cv2.VideoWriter(output_filename, fourcc, 30.0, (PHONE_WIDTH, PHONE_HEIGHT))
    
    if not out.isOpened():
        print("Erreur: Impossible de créer le fichier vidéo.")
        cap.release()
        sys.exit(1)

    # Enregistrer le temps de démarrage
    start_time = time.time()
    
    print(f"\n--- Démarrage de la séquence vidéo de {TOTAL_DURATION:.1f} secondes ---")
    print(f"--- Enregistrement dans: {output_filename} ---")
    print("Appuyez sur 'q' pour quitter à tout moment.")
    
    # Variables pour suivre l'état de la détection et les mots enregistrés
    recorded_gloss = []
    last_word_index = -1
    
    try:
        current_word = "READY..."
        
        while True:
            ret, frame = cap.read()
            if not ret:
                print("Erreur: Le flux vidéo s'est arrêté.")
                break

            # Redimensionner et recadrer pour avoir un format téléphone (portrait)
            h, w, _ = frame.shape
            
            # Calculer le ratio pour le crop en portrait (9:16)
            target_ratio = PHONE_WIDTH / PHONE_HEIGHT
            current_ratio = w / h
            
            if current_ratio > target_ratio:
                # Frame est trop large, crop horizontalement
                new_w = int(h * target_ratio)
                start_x = (w - new_w) // 2
                frame = frame[:, start_x:start_x + new_w]
            else:
                # Frame est trop haute, crop verticalement
                new_h = int(w / target_ratio)
                start_y = (h - new_h) // 2
                frame = frame[start_y:start_y + new_h, :]
            
            # Redimensionner à la résolution du téléphone
            frame = cv2.resize(frame, (PHONE_WIDTH, PHONE_HEIGHT))

            # Calcul du temps écoulé depuis le début de la séquence
            elapsed_time = time.time() - start_time
            
            # Vitesse de la séquence: La boucle s'arrête exactement à la fin de la durée totale
            if elapsed_time >= TOTAL_DURATION:
                break

            # --- Logique de Séquencement et d'Enregistrement ---
            current_time_marker = 0.0
            current_word = "..." # Mot affiché si en attente
            current_word_index = -1
            
            for index, (word, duration) in enumerate(WORD_SEQUENCE):
                current_time_marker += duration
                if elapsed_time < current_time_marker:
                    current_word = word
                    current_word_index = index
                    break
            
            # Enregistrement du gloss: ajouter le mot à la phrase uniquement lorsqu'il change
            if current_word_index != -1 and current_word_index != last_word_index:
                # Ajout seulement si ce n'est pas le marqueur d'attente
                if current_word != "...":
                    recorded_gloss.append(current_word)
                last_word_index = current_word_index
            
            # --- Affichage du Texte sur la Frame ---
            h, w, _ = frame.shape
            
            # 1. Afficher le Mot Actuel (en haut, couleur sombre et grande taille)
            # Ajuster la taille de police pour le format portrait
            current_font_scale = 1.5
            current_thickness = 3
            cv2.putText(frame, current_word, (20, 70), cv2.FONT_HERSHEY_SIMPLEX, 
                        current_font_scale, (40, 40, 40), current_thickness, cv2.LINE_AA)
            
            # 2. Afficher la Phrase Accumulée (en bas, en gras et en jaune/cyan)
            full_sentence = "GLOSS: " + " ".join(recorded_gloss)
            
            # Encadrer le texte du bas pour plus de clarté
            text_size_sentence, baseline_sentence = cv2.getTextSize(full_sentence, cv2.FONT_HERSHEY_SIMPLEX, 0.9, 2)
            # Fond noir derrière la phrase
            cv2.rectangle(frame, (10, h - 70 - text_size_sentence[1]), 
                          (20 + text_size_sentence[0], h - 40), (0, 0, 0), cv2.FILLED)
            
            # Afficher le texte de la phrase en jaune vif
            cv2.putText(frame, full_sentence, (20, h - 50), cv2.FONT_HERSHEY_SIMPLEX, 0.9, (0, 255, 255), 2, cv2.LINE_AA)

            # 3. Afficher le temps écoulé (toujours en haut pour l'information)
            cv2.putText(frame, f"Time: {elapsed_time:.1f}s", (w - 150, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 255), 2, cv2.LINE_AA)
            
            # Écrire la frame dans le fichier vidéo
            out.write(frame)
            
            # Afficher la fenêtre
            cv2.imshow('ASL Gloss Sequence Simulation', frame)

            # Vérifier si l'utilisateur appuie sur 'q' pour quitter
            if cv2.waitKey(1) & 0xFF == ord('q'):
                break
            
    finally:
        # Nettoyage
        cap.release()
        out.release()
        cv2.destroyAllWindows()
        print("\n--- Séquence de test terminée ---")
        print(f"Gloss enregistré: {' '.join(recorded_gloss)}")
        print(f"Vidéo sauvegardée: {output_filename}")
        print("---------------------------------")

if __name__ == "__main__":
    run_timed_webcam_display()