#importing all the required libraries and modules
import pandas as pd
from pathlib import Path

data_path = Path(r'C:\Users\anton\OneDrive\Desktop\New begining\DE Project\raw_data')   

#creating a list of all file names 
file_names  = ['olist_customers_dataset','olist_geolocation_dataset', 'olist_order_items_dataset',
               'olist_order_payments_dataset', 'olist_order_reviews_dataset', 'olist_orders_dataset',
               'olist_products_dataset', 'olist_sellers_dataset', 'product_category_name_translation']

#function to read all the csv_files into a dataframe
def read_files(): 
    for name in file_names:
        globals()[f'{name}'] = pd.read_csv(data_path / f'{name}.csv')

def initial_eda():
    for name in file_names:
        print('The name of the dataframe is : ', name)
        df = globals()[name]
        print('The first 5 rows in the dataframe is  : \n', df.head(5))
        print('The columns in the dataframe is : ', df.columns)
        print('The shape of the dataframe is : ', df.shape)
        print('The information of the dataframe is:')
        df.info()
        print('The description of the dataframe is : \n ', df.describe(include='all'))
        print('\nMissing values:')
        print(df.isnull().sum())
        print('\nDuplicate rows:')
        print(df.duplicated().sum())
        print('\nUnique values:')
        print(df.nunique())
        print('\n \n')


read_files() #function call to read all the csv files and store them in dataframes
initial_eda()#function to understand the basics of the dataframes
