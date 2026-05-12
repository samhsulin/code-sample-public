import googlemaps
import json
import pandas as pd
from tqdm import tqdm

with open("src/google_key.txt") as f:
    gmaps = googlemaps.Client(
        key=f.readlines()[0],
        queries_per_minute=3000
    )

# copied from https://tehelg.github.io/Helgerman_JMP.pdf, converted to Excel table using LLM tools, saved as UTF-8 CSV
with open("data/raw/Helgerman_JMP_D3.csv") as f:
    med_schools = pd.read_csv(f)
    med_schools[['gmaps_county_long','gmaps_county_short','state_abb']] = ""

# print(med_schools.loc[:,med_schools.columns.str.startswith('gmaps')])

try:
    out = pd.read_csv('data/temp/med_school_county.csv',dtype=str)
    # start at last row with nonmissing gmaps_county_long
    start = out['gmaps_county_long'].notna()[::-1].idxmax()
except Exception as e:
    print(repr(e), ": no initial file; starting anew") # sanity check: e is EmptyDataError or FileNotFoundError

	# write copy of first pass crosswalk to csv if file not found or is empty
    med_schools.to_csv(
        'data/temp/med_school_county.csv',
        header=True,
        index=False,
        mode="w"
    )
    out = pd.read_csv('data/temp/med_school_county.csv',dtype=str)
    start = 0

length = input("# of rows to run (defaults to all): \n")
if not length.isdigit(): # if input is empty or has non-digits
    end = len(med_schools[:])
else:
    end = int(length) + start

for i in tqdm(range(start,end),initial=start,total=len(med_schools)):
    # i = 4 # for debugging 
    school_name = out.loc[i,"Medical School"]
    if school_name == "Total":
        # skip this row
        continue

    # print(location_raw)
    geocode_result = gmaps.geocode(
        components={'locality': school_name,'country': 'US'}
    )

    if geocode_result:
        # write API result to console for debugging
        tqdm.write(json.dumps(geocode_result[0])) 
        # check if administrative_area_level_2 (i.e. county entity) is found
        # if not, try places autocomplete instead
        types = pd.json_normalize(geocode_result[0]['address_components'],['types'])

    if geocode_result == [] or not (types[0].str.contains('administrative_area_level_2').any()):
        try:
            places_result0 = gmaps.places_autocomplete(school_name, components={'country': 'us'}, types='geocode')[0]
        except IndexError: # if no places found either, skip for later review
             continue
        # print(places_result0)
        place_id = places_result0['place_id']
        geocode_result = gmaps.geocode(place_id=place_id)

    geocode_result_df=pd.DataFrame.from_dict(pd.json_normalize(geocode_result[0],"address_components"), orient='columns')
    geocode_result_df = geocode_result_df.explode("types")
    geocode_result_df = geocode_result_df.loc[geocode_result_df["types"] != "political"]

    # extract county names; counties are 'administrative_area_level_2'
    try:
        short_name = geocode_result_df.loc[geocode_result_df['types']=="administrative_area_level_2", 'short_name'].values[0]
        long_name = geocode_result_df.loc[geocode_result_df['types']=="administrative_area_level_2", 'long_name'].values[0]
        state_abb = geocode_result_df.loc[geocode_result_df['types']=="administrative_area_level_1", 'short_name'].values[0]
    except IndexError: # some more edge cases like Baltimore, MD and its neighborhoods; Baltimore is an independent city and not quite a county
         continue

    # print(short_name)
    # print(long_name)

    # NOTE: "short_name" uses strict title case, strips some characters, and shortens words like "Saint" to "St". "long_name" preserves things like periods for abbreviations and irregular capitalizations; e.g., "St. Croix County" or "DeKalb County" (the respective short names are "St Croix County" and "Dekalb County")

    out.loc[i,'gmaps_county_short'] = short_name
    out.loc[i,'gmaps_county_long'] = long_name
    out.loc[i,'state_abb'] = state_abb

    # print(unmatched_localities)
    out = out.merge(
        med_schools,
        "left",
        on=["Medical School"],
        suffixes=["","_master"]
    )
    # out['county_fips']=out['county_fips_firstpass']
    out.drop(columns=out.columns[out.columns.str.endswith("_master")],inplace=True)
    out.to_csv("data/temp/med_school_county.csv", index=False)
    
    # time.sleep(np.random.uniform(0.01,0.03))