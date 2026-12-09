# U.S. Flight Delay Explorer
Team Members: Joshua He

Run the following prompts from the project folder

### Load Data
``` bash
python run setup/load_Q12026.py
python run setup/load_lookup_tables.py
```

### Setup Relational Database
Execute create_relational_db.sql in your MySQL client, or run:
```
mysql -u YOUR_MYSQL_USERNAME -p < create_relational_db.sql
```

### Launch Interface
```bash
streamlit run project_interface.py
```

Enter your MySQL credentials in the sidebar, select a report, choose the sort order and number of results, then click Run.