# resize_videos

**Batch-resize every MP4 video in a folder to half its size with ffmpeg, without touching the originals.**

![Shell: Bash](https://img.shields.io/badge/shell-Bash-4EAA25?logo=gnubash&logoColor=white)
![Requires: ffmpeg](https://img.shields.io/badge/requires-ffmpeg-007808?logo=ffmpeg&logoColor=white)
![License: Apache 2.0](https://img.shields.io/badge/license-Apache%202.0-blue)

[English](#english) | [العربية](#arabic)

---

<a id="english"></a>

## English

### Overview

`resize_videos.sh` scales down all `.mp4` videos in the current folder using ffmpeg — half the original size by default. The resized copies are saved under the same file names in a `resized` subfolder; the original videos are left unchanged.

### What it does

1. **Checks for ffmpeg.** If `ffmpeg` is not installed, it prints `ffmpeg is not installed` and exits.
2. **Finds the videos.** It collects every `*.mp4` file in the current folder (case-insensitive, so `.MP4` is included too; subfolders are not searched). If there are none, it prints `No mp4 files found in this folder` and exits.
3. **Creates the output folder** `./resized` (no error if it already exists).
4. **Resizes each video** to the requested percentage, keeping the aspect ratio. Width and height are rounded down to even numbers, which the H.264 codec requires (`scale=trunc(iw*0.5/2)*2:trunc(ih*0.5/2)*2` at the default 50%).
5. **Saves the result** as `resized/<original name>`, with the audio stream copied instead of re-encoded, and with `+faststart` so the file starts playing before it is fully downloaded.
6. **Skips files already in `resized/`** unless `--force` is given, so a second run does not redo work.
7. **Reports what happened:** per-file size before and after, the total saving, and a count of converted, skipped and failed files.

### Requirements

- Bash
- [ffmpeg](https://ffmpeg.org/)

On Debian/Ubuntu, for example:

```bash
sudo apt install ffmpeg
```

### Installation

```bash
git clone https://github.com/fahad4x4/resize_videos.git
cd resize_videos
chmod +x resize_videos.sh
```

### Usage

Run the script from inside the folder that holds your videos (no `sudo` needed):

```bash
cd /path/to/your/videos
/path/to/resize_videos/resize_videos.sh
```

Or copy `resize_videos.sh` into that folder and run:

```bash
./resize_videos.sh
```

The resized videos appear in `./resized`.

### Options

| Option | Meaning |
| --- | --- |
| `-h`, `--help` | Show usage and exit |
| `-V`, `--version` | Show the script version and exit |
| `-p`, `--percent N` | Scale to N% of the original (default `50`, allowed 1–99) |
| `-c`, `--crf N` | H.264 quality, lower is better and bigger (0–51) |
| `-o`, `--out DIR` | Output folder (default `resized`) |
| `-f`, `--force` | Overwrite files that already exist in the output folder |
| `-n`, `--dry-run` | Show the ffmpeg command for each file, change nothing |
| `-q`, `--quiet` | Print warnings and errors only |

```bash
./resize_videos.sh --percent 25
./resize_videos.sh --crf 28 --force
./resize_videos.sh -n            # see the exact ffmpeg commands first
```

If the audio codec cannot be stored in MP4 (for example Opus), the file is retried once with AAC so the video is not lost. A failed conversion removes its half-written output.

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Every video was converted or skipped |
| `1` | At least one video failed |

### Project structure

```
resize_videos/
├── resize_videos.sh   # The resize script
├── README.md          # This file
└── LICENSE            # Apache License 2.0
```

### License

This project is licensed under the [Apache License 2.0](LICENSE).

### Author

**Fahad ALGhathbar**, GitHub: [@fahad4x4](https://github.com/fahad4x4)

---

<a id="arabic"></a>

## العربية

<div dir="rtl">

### نظرة عامة

يقوم السكربت `resize_videos.sh` بتصغير جميع مقاطع الفيديو بصيغة `.mp4` في المجلد الحالي باستخدام ffmpeg — إلى نصف الحجم افتراضيًا. تُحفَظ النسخ المصغّرة بالأسماء نفسها داخل مجلد فرعي باسم `resized`، وتبقى مقاطع الفيديو الأصلية دون تغيير.

### ماذا يفعل

1. **التحقق من وجود ffmpeg:** إذا لم يكن `ffmpeg` مثبتًا، يطبع رسالة بذلك ثم يخرج.
2. **البحث عن مقاطع الفيديو:** يجمع كل ملفات `*.mp4` في المجلد الحالي (دون تمييز بين الأحرف الكبيرة والصغيرة، فتُشمل ملفات `.MP4` أيضًا، ولا يبحث في المجلدات الفرعية). إذا لم يجد أي ملف، يطبع رسالة بذلك ثم يخرج.
3. **إنشاء مجلد الإخراج** `./resized` (دون خطأ إذا كان موجودًا مسبقًا).
4. **تصغير كل مقطع** إلى النسبة المطلوبة مع الحفاظ على نسبة الأبعاد، وتقريب العرض والارتفاع لأسفل إلى أعداد زوجية كما يتطلب ترميز H.264 (`scale=trunc(iw*0.5/2)*2:trunc(ih*0.5/2)*2` عند 50% الافتراضية).
5. **حفظ النتيجة** باسم `resized/<الاسم الأصلي>`، مع **نسخ** مسار الصوت بدل إعادة ترميزه، وبـ `+faststart` ليبدأ التشغيل قبل اكتمال التنزيل.
6. **تخطّي الملفات الموجودة** في `resized/` إلا مع `--force`، فلا يعيد العمل عند تشغيله مرة ثانية.
7. **تقرير بما حدث:** حجم كل ملف قبل وبعد، وإجمالي التوفير، وعدد المحوَّل والمتخطّى والفاشل.

### المتطلبات

- Bash
- [ffmpeg](https://ffmpeg.org/)

على Debian أو Ubuntu مثلًا:

```bash
sudo apt install ffmpeg
```

### التثبيت

```bash
git clone https://github.com/fahad4x4/resize_videos.git
cd resize_videos
chmod +x resize_videos.sh
```

### الاستخدام

شغّل السكربت من داخل المجلد الذي يحتوي على مقاطع الفيديو (لا حاجة إلى `sudo`):

```bash
cd /path/to/your/videos
/path/to/resize_videos/resize_videos.sh
```

أو انسخ `resize_videos.sh` إلى ذلك المجلد ثم شغّله:

```bash
./resize_videos.sh
```

ستجد المقاطع المصغّرة في المجلد `./resized`.

### الخيارات

| الخيار | المعنى |
| --- | --- |
| `-h`، `--help` | عرض الاستخدام والخروج |
| `-V`، `--version` | عرض إصدار السكربت والخروج |
| `-p`، `--percent N` | التصغير إلى N% من الأصل (الافتراضي `50`، المسموح 1–99) |
| `-c`، `--crf N` | جودة H.264، الأقل أفضل وأكبر حجمًا (0–51) |
| `-o`، `--out DIR` | مجلد الإخراج (الافتراضي `resized`) |
| `-f`، `--force` | استبدال الملفات الموجودة في مجلد الإخراج |
| `-n`، `--dry-run` | عرض أمر ffmpeg لكل ملف دون تنفيذ |
| `-q`، `--quiet` | إظهار التحذيرات والأخطاء فقط |

```bash
./resize_videos.sh --percent 25
./resize_videos.sh --crf 28 --force
./resize_videos.sh -n            # اعرض أوامر ffmpeg أولًا
```

إذا تعذّر نسخ ترميز الصوت إلى MP4 (مثل Opus) يُعاد المحاولة مرة واحدة بترميز AAC فلا يُفقد المقطع. وعند فشل التحويل يُحذف الملف الناقص فورًا.

### رموز الخروج

| الرمز | المعنى |
| --- | --- |
| `0` | حُوّل كل مقطع أو تُخطّي |
| `1` | فشل مقطع واحد على الأقل |

### هيكل المشروع

```
resize_videos/
├── resize_videos.sh   # سكربت التصغير
├── README.md          # هذا الملف
└── LICENSE            # رخصة Apache 2.0
```

### الرخصة

هذا المشروع مرخّص بموجب [رخصة Apache 2.0](LICENSE).

### المؤلف

**فهد الغثبر (Fahad ALGhathbar)**، على GitHub: [@fahad4x4](https://github.com/fahad4x4)

</div>
