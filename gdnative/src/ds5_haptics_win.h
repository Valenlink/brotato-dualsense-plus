#ifndef DS5_HAPTICS_WIN_H
#define DS5_HAPTICS_WIN_H

#ifdef __cplusplus
extern "C" {
#endif

int ds5_haptics_win_open(int device_id, const char *hid_path);
int ds5_haptics_win_find_waveout_device(const char *hid_path);
int ds5_haptics_win_is_available(int device_id);
int ds5_haptics_win_play(int device_id,
	const float *amplitude_points, int amplitude_count,
	const float *frequency_points, int frequency_count, float intensity,
	float left_gain, float right_gain, float pitch_scale);
void ds5_haptics_win_stop(int device_id);
void ds5_haptics_win_close(int device_id);

#ifdef __cplusplus
}
#endif

#endif
