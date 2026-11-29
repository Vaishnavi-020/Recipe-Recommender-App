"""Seed an empty, migrated PostgreSQL demo database only."""
import argparse, csv, os
from pathlib import Path
from sqlalchemy import create_engine, text

p = Path(__file__).resolve().parent

def read(name):
    with (p / (name + '.csv')).open(encoding='utf-8', newline='') as f:
        return list(csv.DictReader(f))

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--confirm-demo', action='store_true', required=True)
    args = parser.parse_args()
    engine = create_engine(os.environ['DEMO_DATABASE_URL'])
    if engine.dialect.name != 'postgresql' or not engine.url.database.endswith('_demo'):
        raise RuntimeError('Use a PostgreSQL database ending in _demo')
    with engine.begin() as conn:
        for table in ('recipes','ingredients','alias_names','recipe_ingredient'):
            if conn.execute(text(f'SELECT EXISTS (SELECT 1 FROM {table})')).scalar_one():
                raise RuntimeError(f'{table} is not empty; refusing to seed')
        ids = {}
        for r in read('ingredients'):
            ids[r['ingredient_id']] = conn.execute(text('INSERT INTO ingredients (canonical_name) VALUES (:canonical_name) RETURNING ingredient_id'), {'canonical_name':r['canonical_name']}).scalar_one()
        for r in read('recipes'):
            for k in ('recipe_id','total_time_minutes','ingredient_count'): r[k]=int(r[k])
            r['url']=r['url'] or None
            conn.execute(text('INSERT INTO recipes (recipe_id,recipe_title,cuisine,instructions,total_time_minutes,ingredient_count,url,image_url) VALUES (:recipe_id,:recipe_title,:cuisine,:instructions,:total_time_minutes,:ingredient_count,:url,:image_url)'),r)
        for r in read('alias_names'):
            conn.execute(text('INSERT INTO alias_names (ingredient_id,alias_name) VALUES (:ingredient_id,:alias_name)'),{'ingredient_id':ids[r['ingredient_id']], 'alias_name':r['alias_name']})
        for r in read('recipe_ingredient'):
            r['ingredient_id']=ids[r['ingredient_id']]; r['recipe_id']=int(r['recipe_id']); r['ingredient_attribute']=r['ingredient_attribute'] or None
            conn.execute(text('INSERT INTO recipe_ingredient (recipe_id,ingredient_id,raw_ingredient_name,ingredient_attribute) VALUES (:recipe_id,:ingredient_id,:raw_ingredient_name,:ingredient_attribute)'),r)
        if conn.execute(text("SELECT EXISTS (SELECT 1 FROM pg_matviews WHERE schemaname='public' AND matviewname='ingredient_statistics')")).scalar_one():
            conn.execute(text('REFRESH MATERIALIZED VIEW public.ingredient_statistics'))
        else:
            print('Create your existing ingredient_statistics materialized view before running recommendations.')
    engine.dispose()
    print('Demo seed committed.')

if __name__ == '__main__': main()
