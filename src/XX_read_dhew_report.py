import re
from pypdf import PdfReader
import pandas as pd
from io import StringIO
import ocrmypdf
import glob, os

# NOTE: this is necessary in environments that have a different PATH; append additional directories as needed to ensure Python can find libraries
# os.environ['PATH'] = '/opt/homebrew/bin:' + os.environ.get('PATH', '')

out = pd.DataFrame()
headers = "state,school,total DHEW,R&D total,R&D conduct,R&D plant,graduate total,graduate training,graduate fellowships,undergraduate training and fellowships,teaching facilities etc,general support,other\n"

for scan in range(67,70):
    # scan = 68
    raw_report = glob.glob(f"data/raw/dhew_report/chi-62487225-{scan}-*.pdf")[0]
    ocrmypdf.ocr(
        raw_report,
        f"data/raw/dhew_report/report-p{scan}-ocrmypdf.pdf", 
        force_ocr=True
    )
    page = PdfReader(f"data/raw/dhew_report/report-p{scan}-ocrmypdf.pdf").pages[0]
    text = page.extract_text(
        extraction_mode="layout", 
        layout_mode_space_vertically=False
    )
    # skip header lines
    text = '\n'+'\n'.join(text.split('\n')[5:])
    # print(text)

    # manually clean up page-specific poor OCR
    if scan == 67:
        text = re.sub(r" \.","",text)
        # somehow the second 938 field didn't get scanned
        text = re.sub("Davis 2,265 938","Davis 2,265 938 938",text)
        text = re.sub("Tl1","Ill",text)
        text = re.sub("4l","41",text)
    if scan == 68:
        text = re.sub(r"% ,","4",text)
        text = re.sub("Washington U Sch Med - ","Washington U Sch Med ",text)

    # tidy text into CSV
    ## convert space left by state header into explicit empty field
    text = re.sub(r"\n {4}","\n,",text)
    ## remove commas from within numbers
    text = re.sub(r"(?<=\d) ?, ?(?=\d)","",text)
    ## remove dollar symbol
    text = re.sub(r"\$","",text)
    ## delimit numeric fields
    text = re.sub(r" ([\d-])",r",\1",text)
    ## delimit state field in header rows
    text = re.sub(r"\n([A-z]+) ",r"\n\1,",text)
    ## squish whitespace around commas
    text = re.sub(r" *, *",r",",text)
    # print(text)

    def check_row_size(line: list[str]):
        return len(line.split(',')) == 13 and line
    
    df_rows = []
    for line in text.splitlines():
        if row := check_row_size(line):
            df_rows.append(row)

    df = pd.read_csv(
        StringIO(headers+'\n'.join(df_rows)),
        na_values = "-"
    )
    # original report only lists state for first school in group; forward-fill
    df['state'] = df['state'].ffill()

    # convert all numeric columns to Int64 (nullable integer type)
    numeric_cols = df.select_dtypes('number')
    df[numeric_cols.columns] = numeric_cols.astype('Int64')
    df.dtypes

    # print(df)

    out = pd.concat([out,df], ignore_index=True)


# basic sanity tests
out['test total'] = out[['R&D total','graduate total','undergraduate training and fellowships','teaching facilities etc','general support','other']].sum(axis=1)
out['test R&D total'] = out[['R&D conduct','R&D plant']].sum(axis=1)
out['test grad total'] = out[['graduate training','graduate fellowships']].sum(axis=1)

print(out[out['test total'] != out['total DHEW']])
print(out[out['test R&D total'] != out['R&D total']])
print(out[out['test grad total'] != out['graduate total']])

# ad-hoc corrections
out.loc[out['school'] == "U Kentucky Col Med", 'other'] = 370

out = out.loc[:,~out.columns.str.startswith('test')]

# out.drop_duplicates("academic_year", inplace=True)
# out.drop(len(out), inplace=True)

# print(out)
out.to_csv("data/raw/dhew_report/dhew_funding_report.csv",index=False)