docker compose exec mongo mongoimport --username=root --password=example --authenticationDatabase=admin --host=mongo --db=test --file=/app/accountants.json --jsonArray
