matching = require './matching'
scoring = require './scoring'
time_estimates = require './time_estimates'
feedbacks = require './feedback_locales'

default_locale = 'en'

time = -> (new Date()).getTime()

zxcvbn = (password, user_inputs = [], options = {}) ->
  start = time()
  sanitized_inputs = []
  for arg in user_inputs
    if typeof arg in ["string", "number", "boolean"]
      sanitized_inputs.push arg.toString().toLowerCase()
  matching.set_user_input_dictionary sanitized_inputs
  matches = matching.omnimatch password
  result = scoring.most_guessable_match_sequence password, matches
  result.calc_time = time() - start
  attack_times = time_estimates.estimate_attack_times result.guesses
  for prop, val of attack_times
    result[prop] = val
  locale = options.locale or default_locale
  fb = feedbacks[locale] or feedbacks[default_locale]
  result.feedback = fb.get_feedback result.score, result.sequence
  result

zxcvbn.setLocale = (locale) ->
  default_locale = locale

zxcvbn.addLocale = (locale, feedbackModule) ->
  feedbacks[locale] = feedbackModule

module.exports = zxcvbn
