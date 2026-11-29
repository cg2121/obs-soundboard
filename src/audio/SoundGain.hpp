#pragma once

#include <obs.hpp>

/* Internal audio filter that the soundboard puts on its player to apply the
 * per-sound volume, without touching the source's own volume (the mixer
 * fader stays the soundboard's master volume). */

#define SOUND_GAIN_FILTER_ID "soundboard_sound_gain"

void SoundGainRegister();

/* Finds the gain filter on the source or adds it as the first filter. */
obs_source_t *SoundGainGet(obs_source_t *source);

/* Sets the gain (1.0 = unchanged). */
void SoundGainSet(obs_source_t *source, float gain);
