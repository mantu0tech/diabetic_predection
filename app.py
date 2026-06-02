import streamlit as st
import pandas as pd
import joblib

# ---------------------------
# PAGE CONFIG
# ---------------------------
st.set_page_config(
    page_title="Diabetes Predictor",
    page_icon="🩺",
    layout="wide"
)

# ---------------------------
# CUSTOM CSS
# ---------------------------
st.markdown("""
<style>

.stApp {
    background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
}

.main-title {
    text-align:center;
    font-size:3rem;
    font-weight:bold;
    color:#0F172A;
    margin-bottom:10px;
}

.subtitle {
    text-align:center;
    color:#475569;
    font-size:1.1rem;
    margin-bottom:30px;
}

.card {
    background:white;
    padding:25px;
    border-radius:20px;
    box-shadow:0px 5px 20px rgba(0,0,0,0.1);
    margin-bottom:20px;
}

.result-card {
    padding:20px;
    border-radius:15px;
    text-align:center;
    font-size:22px;
    font-weight:bold;
}

.high-risk {
    background:#fee2e2;
    color:#b91c1c;
}

.low-risk {
    background:#dcfce7;
    color:#15803d;
}

.footer {
    text-align:center;
    margin-top:30px;
    color:gray;
}

</style>
""", unsafe_allow_html=True)

# ---------------------------
# LOAD MODEL
# ---------------------------
model = joblib.load("diabetes_model.joblib")
scaler = joblib.load("scaler.joblib")

# ---------------------------
# HEADER
# ---------------------------
st.markdown(
    '<div class="main-title">🩺 Diabetes Prediction System</div>',
    unsafe_allow_html=True
)

st.markdown(
    '<div class="subtitle">Machine Learning Powered Diabetes Risk Assessment</div>',
    unsafe_allow_html=True
)

# ---------------------------
# INPUT SECTION
# ---------------------------
st.markdown('<div class="card">', unsafe_allow_html=True)

st.subheader("Patient Information")

col1, col2 = st.columns(2)

with col1:
    preg = st.number_input("Pregnancies", 0, 20, 1)
    gluco = st.number_input("Glucose", 0, 200, 100)
    bp = st.number_input("Blood Pressure", 0, 150, 70)
    skin = st.number_input("Skin Thickness", 0, 100, 20)

with col2:
    insulin = st.number_input("Insulin", 0, 900, 80)
    bmi = st.number_input("BMI", 0.0, 70.0, 25.0)
    dpf = st.number_input("Diabetes Pedigree Function", 0.0, 3.0, 0.5)
    age = st.number_input("Age", 1, 120, 30)

st.markdown('</div>', unsafe_allow_html=True)

# ---------------------------
# PREDICTION BUTTON
# ---------------------------
predict_btn = st.button(
    "🔍 Predict Diabetes Risk",
    use_container_width=True
)

# ---------------------------
# PREDICTION
# ---------------------------
if predict_btn:

    features = [[
        preg, gluco, bp, skin,
        insulin, bmi, dpf, age
    ]]

    scaled_features = scaler.transform(features)
    prediction = model.predict(scaled_features)

    st.markdown("<br>", unsafe_allow_html=True)

    if prediction[0] == 1:

        st.markdown("""
        <div class="result-card high-risk">
            ⚠️ High Risk of Diabetes Detected
        </div>
        """, unsafe_allow_html=True)

        st.error(
            "Please consult a healthcare professional for proper diagnosis."
        )

    else:

        st.markdown("""
        <div class="result-card low-risk">
            ✅ Low Risk of Diabetes Detected
        </div>
        """, unsafe_allow_html=True)

        st.success(
            "Current indicators suggest a lower likelihood of diabetes."
        )

# ---------------------------
# FOOTER
# ---------------------------
st.markdown("""
<div class="footer">
Developed using Machine Learning • Streamlit • Scikit-Learn
</div>
""", unsafe_allow_html=True)