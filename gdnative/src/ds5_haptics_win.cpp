#define INITGUID
#include <windows.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <mmsystem.h>
#include <mmddk.h>
#include <functiondiscoverykeys_devpkey.h>
#include <propvarutil.h>
#include <cfgmgr32.h>
#include <devpkey.h>
#include <stdint.h>
#include <math.h>
#include <wchar.h>
#include <wctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "ds5_haptics_win.h"

#define DS5_HAPTIC_MAX_DEVICES 16
#define DS5_HAPTIC_MAX_VOICES 16
#define DS5_HAPTIC_MAX_POINTS 48
#define DS5_HAPTIC_TWO_PI 6.28318530717958647692f

struct HapticPoint { float time; float value; };

struct HapticVoice {
	int active;
	uint64_t serial;
	uint64_t start_frame;
	float phase;
	float intensity;
	float left_gain;
	float right_gain;
	float pitch_scale;
	int amplitude_count;
	int frequency_count;
	HapticPoint amplitude[DS5_HAPTIC_MAX_POINTS];
	HapticPoint frequency[DS5_HAPTIC_MAX_POINTS];
};

struct HapticContext {
	int device_id;
	GUID container_id;
	HANDLE audio_thread;
	HANDLE audio_event;
	HANDLE stop_event;
	HANDLE ready_event;
	CRITICAL_SECTION voice_lock;
	int lock_initialized;
	volatile LONG running;
	volatile LONG available;
	volatile LONG64 rendered_frames;
	uint64_t voice_serial;
	HapticVoice voices[DS5_HAPTIC_MAX_VOICES];
};

static HapticContext g_contexts[DS5_HAPTIC_MAX_DEVICES];
static CRITICAL_SECTION g_context_lock;
static INIT_ONCE g_context_once = INIT_ONCE_STATIC_INIT;

static BOOL CALLBACK initialize_contexts(PINIT_ONCE, PVOID, PVOID *) {
	InitializeCriticalSection(&g_context_lock);
	for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) g_contexts[i].device_id = -1;
	return TRUE;
}

static void ensure_contexts(void) {
	InitOnceExecuteOnce(&g_context_once, initialize_contexts, NULL, NULL);
}

template <typename T>
static void release_com(T **value) {
	if (value != NULL && *value != NULL) {
		(*value)->Release();
		*value = NULL;
	}
}

static HapticContext *find_context(int device_id) {
	ensure_contexts();
	for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) {
		if (g_contexts[i].device_id == device_id) return &g_contexts[i];
	}
	return NULL;
}

static HapticContext *allocate_context(int device_id) {
	ensure_contexts();
	EnterCriticalSection(&g_context_lock);
	HapticContext *result = NULL;
	for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) {
		if (g_contexts[i].device_id == device_id) {
			result = &g_contexts[i];
			break;
		}
	}
	if (result == NULL) {
		for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) {
			if (g_contexts[i].device_id < 0) {
				result = &g_contexts[i];
				result->device_id = device_id;
				break;
			}
		}
	}
	LeaveCriticalSection(&g_context_lock);
	return result;
}

static int get_hid_container_id(const char *hid_path, GUID *container_id) {
	if (hid_path == NULL || container_id == NULL) return 0;
	int length = MultiByteToWideChar(CP_UTF8, 0, hid_path, -1, NULL, 0);
	if (length <= 0) return 0;
	wchar_t *wide_path = (wchar_t *)calloc((size_t)length, sizeof(wchar_t));
	if (wide_path == NULL) return 0;
	MultiByteToWideChar(CP_UTF8, 0, hid_path, -1, wide_path, length);
	DEVPROPTYPE property_type = 0;
	ULONG property_size = sizeof(GUID);
	CONFIGRET result = CM_Get_Device_Interface_PropertyW(wide_path,
		&DEVPKEY_Device_ContainerId, &property_type,
		reinterpret_cast<PBYTE>(container_id), &property_size, 0);
	free(wide_path);
	return result == CR_SUCCESS && property_type == DEVPROP_TYPE_GUID
		&& property_size == sizeof(GUID);
}

static float interpolate_points(const HapticPoint *points, int count, float time,
	float fallback)
{
	if (points == NULL || count <= 0) return fallback;
	if (time <= points[0].time) return points[0].value;
	for (int i = 1; i < count; i++) {
		if (time <= points[i].time) {
			float span = points[i].time - points[i - 1].time;
			if (span <= 0.000001f) return points[i].value;
			float alpha = (time - points[i - 1].time) / span;
			return points[i - 1].value
				+ (points[i].value - points[i - 1].value) * alpha;
		}
	}
	return points[count - 1].value;
}

static float soft_clip(float sample) {
	if (sample > 1.5f) return 1.0f;
	if (sample < -1.5f) return -1.0f;
	return sample / (1.0f + fabsf(sample) * 0.35f);
}

static void render_haptics(HapticContext *context, float *left, float *right,
	int frames, int sample_rate)
{
	memset(left, 0, sizeof(float) * (size_t)frames);
	memset(right, 0, sizeof(float) * (size_t)frames);
	EnterCriticalSection(&context->voice_lock);
	uint64_t base_frame = (uint64_t)InterlockedCompareExchange64(
		&context->rendered_frames, 0, 0);
	for (int voice_index = 0; voice_index < DS5_HAPTIC_MAX_VOICES; voice_index++) {
		HapticVoice *voice = &context->voices[voice_index];
		if (!voice->active || voice->amplitude_count <= 0) continue;
		float duration = voice->amplitude[voice->amplitude_count - 1].time;
		for (int frame = 0; frame < frames; frame++) {
			uint64_t absolute_frame = base_frame + (uint64_t)frame;
			if (absolute_frame < voice->start_frame) continue;
			float time = (float)(absolute_frame - voice->start_frame) / (float)sample_rate;
			if (time >= duration) {
				voice->active = 0;
				break;
			}
			float amplitude = interpolate_points(voice->amplitude,
				voice->amplitude_count, time, 0.0f);
			float frequency_value = interpolate_points(voice->frequency,
				voice->frequency_count, time, 0.5f);
			float hz = (60.0f + frequency_value * 150.0f) * voice->pitch_scale;
			if (hz < 35.0f) hz = 35.0f;
			if (hz > 260.0f) hz = 260.0f;
			voice->phase += DS5_HAPTIC_TWO_PI * hz / (float)sample_rate;
			if (voice->phase >= DS5_HAPTIC_TWO_PI) voice->phase -= DS5_HAPTIC_TWO_PI;
			float sample = sinf(voice->phase) * amplitude * voice->intensity;
			left[frame] += sample * voice->left_gain;
			right[frame] += sample * voice->right_gain;
		}
	}
	LeaveCriticalSection(&context->voice_lock);
	for (int frame = 0; frame < frames; frame++) {
		left[frame] = soft_clip(left[frame]);
		right[frame] = soft_clip(right[frame]);
	}
}

static int format_is_float(const WAVEFORMATEX *format) {
	if (format->wFormatTag == WAVE_FORMAT_IEEE_FLOAT) return 1;
	if (format->wFormatTag != WAVE_FORMAT_EXTENSIBLE
		|| format->cbSize < sizeof(WAVEFORMATEXTENSIBLE) - sizeof(WAVEFORMATEX))
		return 0;
	const WAVEFORMATEXTENSIBLE *extensible =
		reinterpret_cast<const WAVEFORMATEXTENSIBLE *>(format);
	return IsEqualGUID(extensible->SubFormat, KSDATAFORMAT_SUBTYPE_IEEE_FLOAT);
}

static void write_render_buffer(BYTE *buffer, UINT32 frames,
	const WAVEFORMATEX *format, const float *left, const float *right)
{
	int channels = (int)format->nChannels;
	memset(buffer, 0, (size_t)frames * format->nBlockAlign);
	if (format_is_float(format) && format->wBitsPerSample == 32) {
		float *output = reinterpret_cast<float *>(buffer);
		for (UINT32 frame = 0; frame < frames; frame++) {
			output[frame * channels + 2] = left[frame];
			output[frame * channels + 3] = right[frame];
		}
	} else if (format->wBitsPerSample == 16) {
		int16_t *output = reinterpret_cast<int16_t *>(buffer);
		for (UINT32 frame = 0; frame < frames; frame++) {
			output[frame * channels + 2] = (int16_t)(left[frame] * 32767.0f);
			output[frame * channels + 3] = (int16_t)(right[frame] * 32767.0f);
		}
	}
}

static IMMDevice *find_dualsense_audio_device(IMMDeviceEnumerator *enumerator,
	const GUID *container_id)
{
	IMMDeviceCollection *collection = NULL;
	if (FAILED(enumerator->EnumAudioEndpoints(eRender, DEVICE_STATE_ACTIVE,
		&collection)) || collection == NULL) return NULL;
	UINT count = 0;
	collection->GetCount(&count);
	IMMDevice *result = NULL;
	for (UINT index = 0; index < count; index++) {
		IMMDevice *device = NULL;
		IPropertyStore *properties = NULL;
		PROPVARIANT endpoint_container;
		PROPVARIANT friendly_name;
		PropVariantInit(&endpoint_container);
		PropVariantInit(&friendly_name);
		if (FAILED(collection->Item(index, &device)) || device == NULL) continue;
		if (SUCCEEDED(device->OpenPropertyStore(STGM_READ, &properties))
			&& properties != NULL
			&& SUCCEEDED(properties->GetValue(PKEY_Device_ContainerId,
				&endpoint_container))
			&& endpoint_container.vt == VT_CLSID
			&& endpoint_container.puuid != NULL
			&& IsEqualGUID(*endpoint_container.puuid, *container_id)) {
			IAudioClient *probe = NULL;
			WAVEFORMATEX *format = NULL;
			if (SUCCEEDED(device->Activate(__uuidof(IAudioClient), CLSCTX_ALL,
				NULL, reinterpret_cast<void **>(&probe))) && probe != NULL
				&& SUCCEEDED(probe->GetMixFormat(&format)) && format != NULL
				&& format->nChannels >= 4) {
				result = device;
				device->AddRef();
				properties->GetValue(PKEY_Device_FriendlyName, &friendly_name);
				fwprintf(stderr, L"[DS5-HAPTICS] device=%ls channels=%u rate=%lu bits=%u\n",
					friendly_name.vt == VT_LPWSTR ? friendly_name.pwszVal : L"DualSense",
					format->nChannels, (unsigned long)format->nSamplesPerSec,
					format->wBitsPerSample);
			}
			if (format != NULL) CoTaskMemFree(format);
			release_com(&probe);
		}
		PropVariantClear(&friendly_name);
		PropVariantClear(&endpoint_container);
		release_com(&properties);
		release_com(&device);
		if (result != NULL) break;
	}
	release_com(&collection);
	return result;
}

extern "C" int ds5_haptics_win_find_waveout_device(const char *hid_path) {
	GUID container_id;
	if (!get_hid_container_id(hid_path, &container_id)) return -1;

	HRESULT com_result = CoInitializeEx(NULL, COINIT_MULTITHREADED);
	IMMDeviceEnumerator *enumerator = NULL;
	IMMDevice *device = NULL;
	LPWSTR endpoint_id = NULL;
	int result = -1;

	HRESULT status = CoCreateInstance(__uuidof(MMDeviceEnumerator), NULL,
		CLSCTX_ALL, __uuidof(IMMDeviceEnumerator),
		reinterpret_cast<void **>(&enumerator));
	if (SUCCEEDED(status) && enumerator != NULL)
		device = find_dualsense_audio_device(enumerator, &container_id);
	if (device != NULL) status = device->GetId(&endpoint_id);
	else status = E_FAIL;

	if (SUCCEEDED(status) && endpoint_id != NULL) {
		UINT count = waveOutGetNumDevs();
		for (UINT index = 0; index < count; index++) {
			size_t endpoint_size = 0;
			MMRESULT mm_result = waveOutMessage(
				reinterpret_cast<HWAVEOUT>(static_cast<UINT_PTR>(index)),
				DRV_QUERYFUNCTIONINSTANCEIDSIZE,
				reinterpret_cast<DWORD_PTR>(&endpoint_size), 0);
			if (mm_result != MMSYSERR_NOERROR
				|| endpoint_size < sizeof(wchar_t)) continue;
			wchar_t *waveout_endpoint =
				reinterpret_cast<wchar_t *>(calloc(1, endpoint_size));
			if (waveout_endpoint == NULL) continue;
			mm_result = waveOutMessage(
				reinterpret_cast<HWAVEOUT>(static_cast<UINT_PTR>(index)),
				DRV_QUERYFUNCTIONINSTANCEID,
				reinterpret_cast<DWORD_PTR>(waveout_endpoint),
				static_cast<DWORD_PTR>(endpoint_size));
			if (mm_result == MMSYSERR_NOERROR
				&& _wcsicmp(endpoint_id, waveout_endpoint) == 0)
				result = static_cast<int>(index);
			free(waveout_endpoint);
			if (result >= 0) break;
		}
	}

	if (result >= 0)
		fwprintf(stderr, L"[DS5-SPEAKER] exact endpoint=%ls waveout=%d\n",
			endpoint_id, result);
	else
		fprintf(stderr, "[DS5-SPEAKER] exact HID/audio endpoint mapping unavailable\n");
	if (endpoint_id != NULL) CoTaskMemFree(endpoint_id);
	release_com(&device);
	release_com(&enumerator);
	if (SUCCEEDED(com_result)) CoUninitialize();
	return result;
}

static DWORD WINAPI audio_thread_main(LPVOID parameter) {
	HapticContext *context = reinterpret_cast<HapticContext *>(parameter);
	HRESULT com_result = CoInitializeEx(NULL, COINIT_MULTITHREADED);
	IMMDeviceEnumerator *enumerator = NULL;
	IMMDevice *device = NULL;
	IAudioClient *client = NULL;
	IAudioRenderClient *render_client = NULL;
	WAVEFORMATEX *format = NULL;
	UINT32 buffer_frames = 0;
	float *left = NULL;
	float *right = NULL;
	HRESULT result = CoCreateInstance(__uuidof(MMDeviceEnumerator), NULL,
		CLSCTX_ALL, __uuidof(IMMDeviceEnumerator),
		reinterpret_cast<void **>(&enumerator));
	if (SUCCEEDED(result) && enumerator != NULL)
		device = find_dualsense_audio_device(enumerator, &context->container_id);
	result = device != NULL ? device->Activate(__uuidof(IAudioClient),
		CLSCTX_ALL, NULL, reinterpret_cast<void **>(&client)) : E_FAIL;
	if (SUCCEEDED(result)) result = client->GetMixFormat(&format);
	if (SUCCEEDED(result) && (format == NULL || format->nChannels < 4
		|| (format->wBitsPerSample != 16 && !format_is_float(format))))
		result = AUDCLNT_E_UNSUPPORTED_FORMAT;
	if (SUCCEEDED(result)) result = client->Initialize(AUDCLNT_SHAREMODE_SHARED,
		AUDCLNT_STREAMFLAGS_EVENTCALLBACK, 0, 0, format, NULL);
	if (SUCCEEDED(result)) result = client->SetEventHandle(context->audio_event);
	if (SUCCEEDED(result)) result = client->GetBufferSize(&buffer_frames);
	if (SUCCEEDED(result)) result = client->GetService(__uuidof(IAudioRenderClient),
		reinterpret_cast<void **>(&render_client));
	if (SUCCEEDED(result)) {
		left = (float *)calloc(buffer_frames, sizeof(float));
		right = (float *)calloc(buffer_frames, sizeof(float));
		if (left == NULL || right == NULL) result = E_OUTOFMEMORY;
	}
	if (SUCCEEDED(result)) result = client->Start();
	InterlockedExchange(&context->available, SUCCEEDED(result) ? 1 : 0);
	SetEvent(context->ready_event);
	if (FAILED(result)) fprintf(stderr,
		"[DS5-HAPTICS] device=%d open failed: 0x%08lx\n",
		context->device_id, (unsigned long)result);

	HANDLE waits[2] = {context->stop_event, context->audio_event};
	while (SUCCEEDED(result)) {
		DWORD wait_result = WaitForMultipleObjects(2, waits, FALSE, 1000);
		if (wait_result == WAIT_OBJECT_0) break;
		if (wait_result != WAIT_OBJECT_0 + 1) continue;
		UINT32 padding = 0;
		result = client->GetCurrentPadding(&padding);
		if (FAILED(result) || padding >= buffer_frames) continue;
		UINT32 writable = buffer_frames - padding;
		BYTE *buffer = NULL;
		result = render_client->GetBuffer(writable, &buffer);
		if (FAILED(result)) continue;
		render_haptics(context, left, right, (int)writable,
			(int)format->nSamplesPerSec);
		write_render_buffer(buffer, writable, format, left, right);
		result = render_client->ReleaseBuffer(writable, 0);
		InterlockedAdd64(&context->rendered_frames, writable);
	}

	InterlockedExchange(&context->available, 0);
	if (client != NULL) client->Stop();
	free(left);
	free(right);
	if (format != NULL) CoTaskMemFree(format);
	release_com(&render_client);
	release_com(&client);
	release_com(&device);
	release_com(&enumerator);
	if (SUCCEEDED(com_result)) CoUninitialize();
	InterlockedExchange(&context->running, 0);
	return 0;
}

static void close_context(HapticContext *context) {
	if (context == NULL) return;
	if (context->stop_event != NULL) SetEvent(context->stop_event);
	if (context->audio_thread != NULL) {
		WaitForSingleObject(context->audio_thread, 3000);
		CloseHandle(context->audio_thread);
	}
	if (context->audio_event != NULL) CloseHandle(context->audio_event);
	if (context->stop_event != NULL) CloseHandle(context->stop_event);
	if (context->ready_event != NULL) CloseHandle(context->ready_event);
	context->audio_thread = NULL;
	context->audio_event = NULL;
	context->stop_event = NULL;
	context->ready_event = NULL;
	InterlockedExchange(&context->available, 0);
	InterlockedExchange(&context->running, 0);
	context->device_id = -1;
}

extern "C" int ds5_haptics_win_open(int device_id, const char *hid_path) {
	HapticContext *existing = find_context(device_id);
	if (existing != NULL && InterlockedCompareExchange(&existing->running, 0, 0))
		return InterlockedCompareExchange(&existing->available, 0, 0) != 0;
	if (existing != NULL) close_context(existing);
	HapticContext *context = allocate_context(device_id);
	if (context == NULL || !get_hid_container_id(hid_path, &context->container_id)) {
		if (context != NULL) context->device_id = -1;
		return 0;
	}
	if (!context->lock_initialized) {
		InitializeCriticalSection(&context->voice_lock);
		context->lock_initialized = 1;
	}
	EnterCriticalSection(&context->voice_lock);
	memset(context->voices, 0, sizeof(context->voices));
	LeaveCriticalSection(&context->voice_lock);
	InterlockedExchange64(&context->rendered_frames, 0);
	InterlockedExchange(&context->available, 0);
	InterlockedExchange(&context->running, 1);
	context->audio_event = CreateEventW(NULL, FALSE, FALSE, NULL);
	context->stop_event = CreateEventW(NULL, TRUE, FALSE, NULL);
	context->ready_event = CreateEventW(NULL, TRUE, FALSE, NULL);
	if (context->audio_event == NULL || context->stop_event == NULL
		|| context->ready_event == NULL) {
		close_context(context);
		return 0;
	}
	context->audio_thread = CreateThread(NULL, 0, audio_thread_main,
		context, 0, NULL);
	if (context->audio_thread == NULL) {
		close_context(context);
		return 0;
	}
	WaitForSingleObject(context->ready_event, 2000);
	return InterlockedCompareExchange(&context->available, 0, 0) != 0;
}

extern "C" int ds5_haptics_win_is_available(int device_id) {
	HapticContext *context = find_context(device_id);
	return context != NULL
		&& InterlockedCompareExchange(&context->available, 0, 0) != 0;
}

extern "C" int ds5_haptics_win_play(int device_id,
	const float *amplitude_points, int amplitude_count,
	const float *frequency_points, int frequency_count, float intensity,
	float left_gain, float right_gain, float pitch_scale)
{
	HapticContext *context = find_context(device_id);
	if (context == NULL || !ds5_haptics_win_is_available(device_id)
		|| amplitude_points == NULL || amplitude_count < 2) return 0;
	if (amplitude_count > DS5_HAPTIC_MAX_POINTS) amplitude_count = DS5_HAPTIC_MAX_POINTS;
	if (frequency_count > DS5_HAPTIC_MAX_POINTS) frequency_count = DS5_HAPTIC_MAX_POINTS;
	EnterCriticalSection(&context->voice_lock);
	int slot = -1;
	uint64_t oldest_serial = UINT64_MAX;
	for (int index = 0; index < DS5_HAPTIC_MAX_VOICES; index++) {
		if (!context->voices[index].active) { slot = index; break; }
		if (context->voices[index].serial < oldest_serial) {
			oldest_serial = context->voices[index].serial;
			slot = index;
		}
	}
	HapticVoice *voice = &context->voices[slot];
	memset(voice, 0, sizeof(*voice));
	voice->active = 1;
	voice->serial = ++context->voice_serial;
	voice->start_frame = (uint64_t)InterlockedCompareExchange64(
		&context->rendered_frames, 0, 0);
	voice->intensity = intensity < 0.0f ? 0.0f : (intensity > 1.5f ? 1.5f : intensity);
	voice->left_gain = left_gain < 0.0f ? 0.0f : left_gain;
	voice->right_gain = right_gain < 0.0f ? 0.0f : right_gain;
	voice->pitch_scale = pitch_scale < 0.5f ? 0.5f : (pitch_scale > 2.0f ? 2.0f : pitch_scale);
	voice->amplitude_count = amplitude_count;
	voice->frequency_count = frequency_count;
	for (int index = 0; index < amplitude_count; index++) {
		voice->amplitude[index].time = amplitude_points[index * 2];
		voice->amplitude[index].value = amplitude_points[index * 2 + 1];
	}
	for (int index = 0; index < frequency_count; index++) {
		voice->frequency[index].time = frequency_points[index * 2];
		voice->frequency[index].value = frequency_points[index * 2 + 1];
	}
	LeaveCriticalSection(&context->voice_lock);
	return 1;
}

extern "C" void ds5_haptics_win_stop(int device_id) {
	ensure_contexts();
	for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) {
		HapticContext *context = &g_contexts[i];
		if (context->device_id < 0 || (device_id >= 0 && context->device_id != device_id)
			|| !context->lock_initialized) continue;
		EnterCriticalSection(&context->voice_lock);
		memset(context->voices, 0, sizeof(context->voices));
		LeaveCriticalSection(&context->voice_lock);
	}
}

extern "C" void ds5_haptics_win_close(int device_id) {
	ensure_contexts();
	for (int i = 0; i < DS5_HAPTIC_MAX_DEVICES; i++) {
		HapticContext *context = &g_contexts[i];
		if (context->device_id < 0 || (device_id >= 0 && context->device_id != device_id))
			continue;
		close_context(context);
	}
}
