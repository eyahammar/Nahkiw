import cv2

# Import your model and prediction function
# from predict_sign import predict_sign

def predict_sign(frame):
    # Replace with your model inference code
    return "hello"  # Example output

def main():
    cap = cv2.VideoCapture(0)
    detected_words = []

    while True:
        ret, frame = cap.read()
        if not ret:
            break

        # Predict the sign/word from the frame
        word = predict_sign(frame)
        if word and (len(detected_words) == 0 or word != detected_words[-1]):
            detected_words.append(word)

        # Display the current word at the bottom
        display_frame = frame.copy()
        cv2.putText(display_frame, word, (50, display_frame.shape[0] - 30),
                    cv2.FONT_HERSHEY_SIMPLEX, 1, (0, 255, 0), 2)

        # Display the list of detected words
        list_text = " ".join(detected_words)
        cv2.putText(display_frame, list_text, (50, display_frame.shape[0] - 60),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 255), 2)

        cv2.imshow('Sign Detection', display_frame)

        if cv2.waitKey(1) & 0xFF == ord('q'):
            break

    cap.release()
    cv2.destroyAllWindows()
    print("Detected words:", detected_words)

if __name__ == "__main__":
    main()
