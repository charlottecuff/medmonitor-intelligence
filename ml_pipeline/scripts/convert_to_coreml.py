"""
Convert LightGBM booster directly to CoreML TreeEnsembleClassifier.
This avoids the ONNX/sklearn version compatibility issues entirely.
"""
import lightgbm as lgb
import coremltools as ct
import os

# Load raw LightGBM booster (no sklearn dependency)
booster = lgb.Booster(model_file="../models/trained/lgbm_booster.txt")
model_dump = booster.dump_model()

feature_names = ["age", "gender", "ap_hi", "ap_lo",
                 "cholesterol", "gluc", "smoke", "alco", "active", "bmi"]

os.makedirs("../models/coreml", exist_ok=True)

# ---------------------------------------------------------------------------
# Build CoreML spec directly (TreeEnsembleClassifier in protobuf)
# ---------------------------------------------------------------------------
spec = ct.proto.Model_pb2.Model()
spec.specificationVersion = 4

# --- Input ---
inp = spec.description.input.add()
inp.name = "float_input"
inp.type.multiArrayType.dataType = ct.proto.FeatureTypes_pb2.ArrayFeatureType.FLOAT32
inp.type.multiArrayType.shape.append(len(feature_names))

# --- Output: class label ---
out_label = spec.description.output.add()
out_label.name = "classLabel"
out_label.type.stringType.MergeFrom(ct.proto.FeatureTypes_pb2.StringFeatureType())
spec.description.predictedFeatureName = "classLabel"
spec.description.predictedProbabilitiesName = "classProbability"

# --- Output: probability dictionary ---
out_prob = spec.description.output.add()
out_prob.name = "classProbability"
out_prob.type.dictionaryType.stringKeyType.MergeFrom(
    ct.proto.FeatureTypes_pb2.StringFeatureType()
)

# --- TreeEnsembleClassifier ---
tec = spec.treeEnsembleClassifier
tec.stringClassLabels.vector.extend(["0", "1"])
# Sigmoid post-transform maps raw score sum → probability (binary classification)
tec.postEvaluationTransform = 2  # Regression_Logistic

te = tec.treeEnsemble
# LightGBM binary crossentropy uses log-odds init; for 50/50 class balance = 0.0
te.basePredictionValue.extend([0.0])
te.numPredictionDimensions = 1

# ---------------------------------------------------------------------------
# Helper: flatten recursive LightGBM tree structure → node list with IDs
# ---------------------------------------------------------------------------
def collect_nodes(subtree, counter):
    """Pre-order DFS: assign node IDs, return {node_id: node_info}."""
    nid = counter[0]
    counter[0] += 1

    if "split_feature" in subtree:            # branch node
        left_id = counter[0]
        left_nodes = collect_nodes(subtree["left_child"], counter)
        right_id = counter[0]
        right_nodes = collect_nodes(subtree["right_child"], counter)
        return {
            nid: ("branch", subtree, left_id, right_id),
            **left_nodes,
            **right_nodes,
        }
    else:                                      # leaf node
        return {nid: ("leaf", subtree)}


# ---------------------------------------------------------------------------
# Iterate trees and add nodes to the CoreML spec
# ---------------------------------------------------------------------------
for tree_id, tree_info in enumerate(model_dump["tree_info"]):
    node_map = collect_nodes(tree_info["tree_structure"], [0])

    for node_id, node_data in node_map.items():
        n = te.nodes.add()
        n.treeId = tree_id
        n.nodeId = node_id

        if node_data[0] == "branch":
            _, subtree, left_id, right_id = node_data
            n.nodeBehavior = 0  # BranchOnValueLessThanEqual
            n.branchFeatureIndex = int(subtree["split_feature"])
            n.branchFeatureValue = float(subtree["threshold"])
            n.trueChildNodeId = left_id
            n.falseChildNodeId = right_id
            n.missingValueTracksTrueChild = bool(subtree.get("default_left", False))
        else:
            _, subtree = node_data
            n.nodeBehavior = 6  # LeafNode
            ei = n.evaluationInfo.add()
            ei.evaluationIndex = 0
            ei.evaluationValue = float(subtree["leaf_value"])

# ---------------------------------------------------------------------------
# Save
# ---------------------------------------------------------------------------
mlmodel = ct.models.MLModel(spec)
mlmodel.short_description = "CVD risk prediction model (LightGBM binary classifier)"
mlmodel.author = "MedMonitor Intelligence"
mlmodel.save("../models/coreml/CVDClassifier.mlmodel")
print("Saved CVDClassifier.mlmodel to models/coreml/")

