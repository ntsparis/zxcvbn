scoring = require('./scoring')

feedback =
  default_feedback:
    warning: ''
    suggestions: [
      "Χρησιμοποίησε μερικές λέξεις, απόφυγε κοινές φράσεις."
      "Δεν απαιτούνται σύμβολα, ψηφία ή κεφαλαία γράμματα."
    ]

  get_feedback: (score, sequence) ->
    # starting feedback
    return @default_feedback if sequence.length == 0

    # no feedback if score is good or great.
    return if score > 2
      warning: ''
      suggestions: []

    # tie feedback to the longest match for longer sequences
    longest_match = sequence[0]
    for match in sequence[1..]
      longest_match = match if match.token.length > longest_match.token.length
    feedback = @get_match_feedback(longest_match, sequence.length == 1)
    extra_feedback = 'Πρόσθεσε μια-δυο λέξεις ακόμα. Οι ασυνήθιστες λέξεις είναι καλύτερες.'
    if feedback?
      feedback.suggestions.unshift extra_feedback
      feedback.warning = '' unless feedback.warning?
    else
      feedback =
        warning: ''
        suggestions: [extra_feedback]
    feedback

  get_match_feedback: (match, is_sole_match) ->
    switch match.pattern
      when 'dictionary'
        @get_dictionary_match_feedback match, is_sole_match

      when 'spatial'
        layout = match.graph.toUpperCase()
        warning = if match.turns == 1
          'Η χρήση διαδοχικών πλήκτρων στην ίδια ευθεία μαντεύεται εύκολα.'
        else
          'Η χρήση του πληκτρολογίου με απλά σχηματικά μοτίβα μαντεύεται εύκολα.'
        warning: warning
        suggestions: [
          'Εφάρμοσε ένα πιο σύνθετο μοτίβο στο πληκτρολόγιο.'
        ]

      when 'repeat'
        warning = if match.base_token.length == 1
          'Επαναλήψεις όπως "aaa" μαντεύονται εύκολα.'
        else
          'Επαναλήψεις όπως "abcabcabc" μαντεύονται ελαφρώς πιο δύσκολα από ό,τι το "abc".'
        warning: warning
        suggestions: [
          'Αποφύγετε επαναλαμβανόμενες λέξεις και χαρακτήρες.'
        ]

      when 'sequence'
        warning: "Ακολουθίες όπως abc ή 6543 μαντεύονται εύκολα."
        suggestions: [
          'Αποφύγετε τις ακολουθίες.'
        ]

      when 'regex'
        if match.regex_name == 'recent_year'
          warning: "Πρόσφατες χρονολογίες μαντεύονται εύκολα."
          suggestions: [
            'Αποφύγετε πρόσφατες χρονολογίες.'
            'Αποφύγετε πρόσφατες χρονολογίες και τις χρονολογίες που σχετίζονται με εσάς.'
          ]

      when 'date'
        warning: "Οι ημερομηνίες συχνά μαντεύονται εύκολα."
        suggestions: [
          'Αποφύγετε ημερομηνίες και χρονολογίες που σχετίζονται με εσάς.'
        ]

  get_dictionary_match_feedback: (match, is_sole_match) ->
    warning = if match.dictionary_name == 'passwords'
      if is_sole_match and not match.l33t and not match.reversed
        if match.rank <= 10
          'Αυτός είναι ένας από τους 10 πιο συχνούς κωδικούς πρόσβασης.'
        else if match.rank <= 100
          'Αυτός είναι ένας από τους 100 πιο συχνούς κωδικούς πρόσβασης.'
        else
          'Αυτός είναι ένας πολύ συχνός κωδικός πρόσβασης.'
      else if match.guesses_log10 <= 4
        'Αυτός μοιάζει με έναν κωδικό πρόσβασης που χρησιμοποιείται συχνά.'
    else if match.dictionary_name == 'english_wikipedia'
      if is_sole_match
        'Μια μεμονωμένη λέξη μαντεύεται εύκολα.'
    else if match.dictionary_name in ['surnames', 'male_names', 'female_names']
      if is_sole_match
        'Μεμονωμένα ονόματα και επώνυμα μαντεύονται εύκολα.'
      else
        'Συνηθισμένα ονόματα και επώνυμα μαντεύονται εύκολα.'
    else
      ''

    suggestions = []
    word = match.token
    if word.match(scoring.START_UPPER)
      suggestions.push "Η χρήση κεφαλαίων γραμμάτων δεν βοηθάει ιδιαίτερα."
    else if word.match(scoring.ALL_UPPER) and word.toLowerCase() != word
      suggestions.push "Η χρήση κεφαλαίων γραμμάτων έναντι πεζών δεν επηρεάζει πόσο εύκολα μαντεύονται οι λέξεις."

    if match.reversed and match.token.length >= 4
      suggestions.push "Οι ανεστραμμένες λέξεις δεν μαντεύονται πιο δύσκολα."
    if match.l33t
      suggestions.push "Προβλέψιμες αντικαταστάσεις, όπως '@' αντί 'α', δεν βοηθούν ιδιαίτερα."

    result =
      warning: warning
      suggestions: suggestions
    result

module.exports = feedback