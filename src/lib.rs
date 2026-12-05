pub mod db;

/// A prediction must contain at least one non-whitespace character.
pub fn is_valid_prediction(text: &str) -> bool {
    !text.trim().is_empty()
}

#[cfg(test)]
mod tests {
    use super::is_valid_prediction;

    #[test]
    fn rejects_blank_predictions() {
        assert!(!is_valid_prediction("  \n "));
        assert!(is_valid_prediction("Удача рядом"));
    }
}
