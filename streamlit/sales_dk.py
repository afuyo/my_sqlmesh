import streamlit as st
import pandas as pd

st.title("Sales DK Demo Streamlit Report")
st.write("""
This report displays data filtered for the product '6050061008967' and the activity 'quoted'.
The data is loaded directly from a local CSV file.
""")

# Specify the path to your CSV file
csv_file_path = "data.csv"  # Ensure this file is in the same directory as your app

# Cache the data load for performance
@st.cache_data
def load_data(file_path):
    return pd.read_csv(file_path)

try:
    df = load_data(csv_file_path)
    st.write("Data loaded successfully!")
    st.dataframe(df)

    # Provide a download button for the CSV data
    csv_data = df.to_csv(index=False).encode('utf-8')
    st.download_button(
        label="Download data as CSV",
        data=csv_data,
        file_name='sales_data_report.csv',
        mime='text/csv'
    )
except Exception as e:
    st.error(f"Error loading data: {e}")
