// checks reviews before they hit the db
function validateReview(req, res, next) {
  const { reviewer_name, rating, comment } = req.body || {};
  const errors = [];

  const bookId = Number(req.params.id);
  if (!Number.isInteger(bookId) || bookId < 1) {
    errors.push('book id has to be a positive number');
  }

  if (typeof reviewer_name !== 'string' || reviewer_name.trim() === '') {
    errors.push('name is required');
  } else if (reviewer_name.trim().length > 100) {
    errors.push('name has to be 100 characters or less');
  }

  // same 1-5 rule as the db
  const r = Number(rating);
  if (typeof rating === 'boolean' || !Number.isInteger(r) || r < 1 || r > 5) {
    errors.push('rating has to be a whole number from 1 to 5');
  }

  if (typeof comment !== 'string' || comment.trim() === '') {
    errors.push('review cant be empty');
  } else if (comment.length > 2000) {
    errors.push('review has to be 2000 characters or less');
  }

  if (errors.length > 0) {
    return res.status(400).json({ errors });
  }

  req.body.reviewer_name = reviewer_name.trim();
  req.body.rating = r;
  req.body.comment = comment.trim();
  next();
}

module.exports = validateReview;