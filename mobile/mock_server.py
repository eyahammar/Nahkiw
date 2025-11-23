from fastapi import FastAPI, File, UploadFile
from fastapi.responses import PlainTextResponse
import uvicorn

app = FastAPI()

@app.post('/predict')
async def predict(image: UploadFile = File(...)):
    # This is a dummy/mock endpoint for demo purposes.
    # In a real setup you'd run a model on the image and return the predicted text.
    # Here we just return a hardcoded sample or echo filename.
    filename = image.filename or 'image'
    # Example: return "Hello" as predicted text
    return PlainTextResponse(content=f"hello (from {filename})")

if __name__ == '__main__':
    uvicorn.run(app, host='0.0.0.0', port=8000)
