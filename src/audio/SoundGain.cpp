#include "SoundGain.hpp"

#include <obs-module.h>

#include <atomic>
#include <cstring>

namespace {

struct SoundGain {
	std::atomic<float> gain{1.0f};
};

const char *sg_name(void *)
{
	return obs_module_text("SoundVolumeFilter");
}

void *sg_create(obs_data_t *, obs_source_t *)
{
	return new SoundGain;
}

void sg_destroy(void *data)
{
	delete static_cast<SoundGain *>(data);
}

obs_audio_data *sg_filter_audio(void *data, obs_audio_data *audio)
{
	const float gain = static_cast<SoundGain *>(data)->gain.load();
	if (gain == 1.0f)
		return audio;

	const size_t channels = audio_output_get_channels(obs_get_audio());
	for (size_t c = 0; c < channels; c++) {
		float *p = reinterpret_cast<float *>(audio->data[c]);
		if (!p)
			continue;
		for (uint32_t i = 0; i < audio->frames; i++)
			p[i] *= gain;
	}
	return audio;
}

} // namespace

void SoundGainRegister()
{
	obs_source_info info = {};
	info.id = SOUND_GAIN_FILTER_ID;
	info.type = OBS_SOURCE_TYPE_FILTER;
	/* Not offered in the "add filter" menu: the soundboard manages it */
	info.output_flags = OBS_SOURCE_AUDIO | OBS_SOURCE_CAP_DISABLED;
	info.get_name = sg_name;
	info.create = sg_create;
	info.destroy = sg_destroy;
	info.filter_audio = sg_filter_audio;
	obs_register_source(&info);
}

obs_source_t *SoundGainGet(obs_source_t *source)
{
	if (!source)
		return nullptr;

	obs_source_t *found = nullptr;
	obs_source_enum_filters(
		source,
		[](obs_source_t *, obs_source_t *filter, void *p) {
			obs_source_t **found = static_cast<obs_source_t **>(p);
			if (!*found && strcmp(obs_source_get_unversioned_id(filter), SOUND_GAIN_FILTER_ID) == 0)
				*found = filter;
		},
		&found);
	if (found)
		return found;

	OBSSourceAutoRelease filter =
		obs_source_create(SOUND_GAIN_FILTER_ID, obs_module_text("SoundVolumeFilter"), nullptr, nullptr);
	if (!filter)
		return nullptr;
	obs_source_filter_add(source, filter);

	/* First in the chain, so the user's filters (a limiter, for example) see
	 * the sound at its own volume */
	size_t n = 0;
	obs_source_enum_filters(source, [](obs_source_t *, obs_source_t *, void *p) { (*static_cast<size_t *>(p))++; },
				&n);
	for (size_t i = 1; i < n; i++)
		obs_source_filter_set_order(source, filter, OBS_ORDER_MOVE_UP);
	return filter.Get();
}

void SoundGainSet(obs_source_t *source, float gain)
{
	obs_source_t *filter = SoundGainGet(source);
	SoundGain *sg = filter ? static_cast<SoundGain *>(obs_obj_get_data(filter)) : nullptr;
	if (sg)
		sg->gain = gain;
}
