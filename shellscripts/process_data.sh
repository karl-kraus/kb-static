# bin/bash
uv run pyscripts/check_files.py
uv run pyscripts/settlements_to_listplace.py
uv run pyscripts/add_categories.py
uv run pyscripts/next_prev.py
uv run pyscripts/split_to_files.py
uv run pyscripts/bibl_to_the_people.py
uv run pyscripts/persons_to_places.py
uv run pyscripts/make_charts_data.py 
uv run pyscripts/make_network.py
uv run pyscripts/make_wc_data.py