import os
import sys
import torch
import numpy as np
import json
# Ensure code/TGCN is in the Python path for imports
sys.path.append(os.path.join(os.path.dirname(__file__), 'code', 'TGCN'))
from tgcn_model import GCN_muti_att
from configs import Config

def load_pose_features(pose_folder):
    feature_path = os.path.join(pose_folder, 'features.npy')
    if not os.path.exists(feature_path):
        raise FileNotFoundError(f"Pose feature file not found: {feature_path}")
    features = np.load(feature_path)
    if features.ndim == 3:
        features = np.expand_dims(features, axis=0)
    return torch.tensor(features).float()

def predict_sign(pose_folder, config_file, checkpoint_file, gloss_map):
    configs = Config(config_file)
    model = GCN_muti_att(configs)
    model.load_state_dict(torch.load(checkpoint_file, map_location='cpu'))
    model.eval()
    features = load_pose_features(pose_folder)
    with torch.no_grad():
        output = model(features)
        pred_idx = output.argmax(dim=1).item()
    print("Predicted sign:", gloss_map.get(pred_idx, "Unknown"))

def get_gloss_map(split_file):
    with open(split_file, 'r', encoding='utf-8') as f:
        data = json.load(f)
    return {i: entry['gloss'] for i, entry in enumerate(data)}

if __name__ == "__main__":
    import sys
    if len(sys.argv) != 2:
        print("Usage: python predict_sign.py <pose_feature_folder>")
        sys.exit(1)
    pose_folder = sys.argv[1]
    config_file = "WLASL/code/TGCN/archived/asl2000/asl2000.ini"
    checkpoint_file = "WLASL/code/TGCN/archived/asl2000/ckpt.pth"
    split_file = "WLASL/data/splits/asl100.json"
    gloss_map = get_gloss_map(split_file)
    predict_sign(pose_folder, config_file, checkpoint_file, gloss_map)