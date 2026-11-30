-- phase 2 stuff

-- reviews table, each review belongs to one book
-- if a book gets deleted its reviews go with it
CREATE TABLE IF NOT EXISTS reviews (
  id SERIAL PRIMARY KEY,
  book_id INTEGER NOT NULL REFERENCES books(id) ON DELETE CASCADE,
  reviewer_name VARCHAR(100) NOT NULL,
  rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMP DEFAULT NOW()
);

-- avg rating and review count for every book
-- left join so books with no reviews still show up with 0
CREATE OR REPLACE VIEW book_ratings AS
SELECT
  b.id AS book_id,
  ROUND(COALESCE(AVG(r.rating), 0), 1) AS avg_rating,
  COUNT(r.id) AS review_count
FROM books b
LEFT JOIN reviews r ON r.book_id = b.id
GROUP BY b.id;

-- indexes so search and filtering stay fast
-- pg_trgm lets ILIKE '%word%' searches use an index, normal ones cant
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE INDEX IF NOT EXISTS idx_books_title ON books USING GIN (title gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_authors_name ON authors USING GIN (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS idx_genres_name ON genres USING GIN (name gin_trgm_ops);

-- these help the joins, genre filter and the reviews lookup
CREATE INDEX IF NOT EXISTS idx_books_author_id ON books (author_id);
CREATE INDEX IF NOT EXISTS idx_books_genre_id ON books (genre_id);
CREATE INDEX IF NOT EXISTS idx_books_publish_date ON books (publish_date);
CREATE INDEX IF NOT EXISTS idx_reviews_book_id ON reviews (book_id);