#if UNITY_EDITOR
using System;
using System.Collections;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Reflection;
using NUnit.Framework;
using UnityEditorInternal;
using Unity.Profiling;
using Unity.Profiling.LowLevel.Unsafe;
using UnityEngine;
using UnityEngine.Profiling;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;
using Newtonsoft.Json;
using Object = UnityEngine.Object;

namespace OurTaiko.Tests
{
    // 临时采样夹具：只在本地运行，结果及本源文件保存在 TestResults/profiler。
    public sealed class PerformanceCaptureTests
    {
        static readonly string Output = Path.GetFullPath("TestResults/profiler");
        static readonly PropertyInfo FrameLimit = typeof(ProfilerDriver).Assembly
            .GetType("UnityEditor.Profiling.ProfilerUserSettings").GetProperty("frameCount");
        int oldLimit, oldRate, oldVsync;
        bool oldEnabled, oldEditor;
        ProfilerMemoryRecordMode oldMemory;
        SongDefinition practiceSong;
        string chartFolder;

        [SetUp] public void Setup()
        {
            Directory.CreateDirectory(Output);
            oldLimit = (int)FrameLimit.GetValue(null);
            oldRate = Application.targetFrameRate; oldVsync = QualitySettings.vSyncCount;
            oldEnabled = ProfilerDriver.enabled; oldEditor = ProfilerDriver.profileEditor;
            oldMemory = ProfilerDriver.memoryRecordMode;
            ProfilerDriver.enabled = false; ProfilerDriver.profileEditor = false;
            ProfilerDriver.SetAreaEnabled(ProfilerArea.CPU, true);
            ProfilerDriver.SetAreaEnabled(ProfilerArea.Memory, true);
            ProfilerDriver.memoryRecordMode = ProfilerMemoryRecordMode.GCAlloc;
            FrameLimit.SetValue(null, 2000);
            QualitySettings.vSyncCount = 0; Application.targetFrameRate = 120;
        }

        [UnityTearDown] public IEnumerator Cleanup()
        {
            ProfilerDriver.enabled = false;
            ProfilerDriver.memoryRecordMode = oldMemory; ProfilerDriver.profileEditor = oldEditor;
            FrameLimit.SetValue(null, oldLimit);
            Application.targetFrameRate = oldRate; QualitySettings.vSyncCount = oldVsync;
            if (SceneSwitcher.Instance != null) Object.Destroy(SceneSwitcher.Instance.gameObject);
            if (practiceSong != null) { Object.Destroy(practiceSong.chart); Object.Destroy(practiceSong); }
            yield return SceneManager.LoadSceneAsync(SceneSwitcher.MenuScene);
            if (chartFolder != null && Directory.Exists(chartFolder)) Directory.Delete(chartFolder, true);
            LocalSongLibrary.EnsureInstance().UseRoot(TestSongs.Root);
            SettingManager.EnsureInstance().UseUnsaved(new GameSettings());
            PlayOptions.ForSeat(0).auto = false;
            ProfilerDriver.enabled = oldEnabled;
        }

        [UnityTest, Timeout(900000)] public IEnumerator A_PracticeCompatibility() => Practice(false);
        [UnityTest, Timeout(900000)] public IEnumerator B_PracticeOptimized() => Practice(true);
        [UnityTest, Timeout(900000)] public IEnumerator C_DanCompatibility() => Dan(false);
        [UnityTest, Timeout(900000)] public IEnumerator D_DanOptimized() => Dan(true);

        static void Settings(bool enabled)
        {
            var settings = new GameSettings();
            settings.play.performanceOptimizations = enabled;
            settings.play.inputDelayMs = 0;
            SettingManager.EnsureInstance().UseUnsaved(settings);
        }
        static Dictionary<string, long> Memory() => new Dictionary<string, long>
        {
            ["monoUsed"] = Profiler.GetMonoUsedSizeLong(),
            ["monoReserved"] = Profiler.GetMonoHeapSizeLong(),
            ["totalAllocated"] = Profiler.GetTotalAllocatedMemoryLong(),
            ["totalReserved"] = Profiler.GetTotalReservedMemoryLong()
        };

        IEnumerator Practice(bool enabled)
        {
            Settings(enabled);
            var apply = AudioEngine.EnsureInstance().ApplyPendingSettingsAsync();
            while (!apply.IsCompleted) yield return null;
            apply.GetAwaiter().GetResult();
            if (SceneSwitcher.Instance != null) Object.Destroy(SceneSwitcher.Instance.gameObject);
            yield return SceneManager.LoadSceneAsync(SceneSwitcher.MenuScene);
            yield return null;
            practiceSong = ScriptableObject.CreateInstance<SongDefinition>();
            practiceSong.chart = new TextAsset("TITLE:Profiler Practice\nBPM:240\nCOURSE:Oni\nLEVEL:8\n#START\n"
                + string.Concat(Enumerable.Repeat("1111,\n", 512)) + "#END\n");
            SceneSwitcher.EnsureInstance().PracticeMode = true;
            yield return TestPlay.Open(practiceSong, "Oni", true);
            var play = Object.FindAnyObjectByType<PlayScene>();
            yield return Waits.Until(() => play.Practice?.Progress != null && play.IsPaused);
            for (int attempt = 0; attempt < 5; attempt++)
            {
                yield return null;
                yield return Waits.Until(() => !SceneSwitcher.Instance.IsInputBlocked);
                // 确认与重开均走真实练习菜单边界。
                play.Practice.Progress.PauseAt(attempt * 4, GameTimeline.FrameTime);
                yield return TestPlay.StartPracticeAttempt(play);
                yield return Waits.Until(() => !play.IsPaused);
                Assert.That(play.Lane1.Record.Inputs, Is.Empty);
                Assert.That(play.Practice.Progress.PerformanceOptimizations, Is.EqualTo(enabled));
                double start = attempt * 4 + 0.5;
                yield return Waits.Until(() => play.SongTime >= start);
                var beginMemory = Memory();
                int collections = GC.CollectionCount(0);
                var gcRecords = StartGcRecorders();
                ProfilerDriver.ClearAllFrames(); ProfilerDriver.enabled = true;
                while (play.SongTime < start + 8) yield return null;
                ProfilerDriver.enabled = false;
                var globalGc = StopGcRecorders(gcRecords);
                var endMemory = Memory();
                int gcCount = GC.CollectionCount(0) - collections;
                WriteCapture("practice-" + (enabled ? "on" : "off") + "-" + (attempt + 1),
                    beginMemory, endMemory, gcCount, globalGc, new { play.Session.Good, play.Session.Ok, play.Session.Bad, play.Session.Score });
                play.TogglePause();
                yield return null;
            }
        }

        IEnumerator Dan(bool enabled)
        {
            Settings(enabled); PlayOptions.ForSeat(0).auto = true;
            chartFolder = Path.Combine(TestSongs.Root, "ProfilerDan");
            Directory.CreateDirectory(chartFolder);
            for (int i = 0; i < 3; i++)
                File.WriteAllText(Path.Combine(chartFolder, i + ".tja"), "TITLE:Profiler Dan " + i
                    + "\nBPM:240\nCOURSE:Oni\nLEVEL:8\n#START\n"
                    + string.Concat(Enumerable.Repeat("1111,\n", 12)) + "#END\n");
            var library = LocalSongLibrary.EnsureInstance(); library.UseRoot(TestSongs.Root);
            var course = DanCourse.Parse("{\"id\":\"local:profiler\",\"title\":\"Profiler\",\"songs\":["
                + string.Join(",", Enumerable.Range(0,3).Select(i => "{\"chart\":{\"course\":\"Oni\"},\"title\":\"Profiler Dan " + i + "\"}"))
                + "],\"exams\":[{\"type\":\"gauge\",\"range\":\"more\",\"value\":[1]},"
                + "{\"type\":\"bad\",\"range\":\"less\",\"value\":[1000]},"
                + "{\"type\":\"good\",\"range\":\"more\",\"value\":[[1],[1],[1]]},"
                + "{\"type\":\"score\",\"range\":\"more\",\"value\":[1]}]}");
            var entry = new DanCourseResolver(library.Songs.Concat(library.Folders.SelectMany(f => f.AllSongs())).ToList(), null).Resolve(course);
            Assert.That(entry.IsPlayable, Is.True, entry.Error);
            yield return SceneManager.LoadSceneAsync(SceneSwitcher.DanSelectScene); yield return null;
            SceneSwitcher.EnsureInstance().PlayDan(entry);
            yield return Waits.Until(() => Object.FindAnyObjectByType<DanPlayScene>() != null, seconds: 40);
            var scene = Object.FindAnyObjectByType<DanPlayScene>();
            var boundaries = new List<object>();
            for (int song = 0; song < 3; song++)
            {
                yield return Waits.Until(() => scene.SongIndex == song && scene.ChartTime >= 1.5 && !scene.SongEnded, seconds: 40);
                Assert.That(scene.Progress.PerformanceOptimizations, Is.EqualTo(enabled));
                Assert.That(scene.Lane.Record.Inputs, Is.Empty);
                scene.Lane.Record.Inputs.Add((song + 1, Online.PlayRecord.TypeOf(false, false)));
                var beginMemory = Memory(); int collections = GC.CollectionCount(0);
                var gcRecords = StartGcRecorders();
                boundaries.Add(new { song, beginMemory, retainedCharts = scene.Run.Charts.Count(c => c != null) });
                ProfilerDriver.ClearAllFrames(); ProfilerDriver.enabled = true;
                while (!scene.SongEnded) yield return null;
                ProfilerDriver.enabled = false;
                var globalGc = StopGcRecorders(gcRecords);
                var endMemory = Memory(); int gcCount = GC.CollectionCount(0) - collections;
                WriteCapture("dan-" + (enabled ? "on" : "off") + "-" + (song + 1), beginMemory, endMemory, gcCount, globalGc,
                    new { scene.Session.Good, scene.Session.Ok, scene.Session.Bad, scene.Session.Score,
                        courseGood = scene.Progress.Total.Good, retainedCharts = scene.Run.Charts.Count(c => c != null) });
            }
            File.WriteAllText(Path.Combine(Output, "dan-" + (enabled ? "on" : "off") + "-boundaries.json"), JsonConvert.SerializeObject(boundaries, Formatting.Indented));
            yield return Waits.Until(() => SceneManager.GetActiveScene().name == SceneSwitcher.DanResultScene, seconds: 40);
            var result = SceneSwitcher.Instance.LastDan;
            Assert.That(result.Songs.Select(s => s.Good), Is.EqualTo(new[] {48,48,48}));
            Assert.That(result.Progress.Total.Good, Is.EqualTo(144));
            Assert.That(result.MaxCombo, Is.EqualTo(144));
            Assert.That(result.Records.Select(r => r.Inputs.Count), Is.EqualTo(new[] {1,1,1}));
            Assert.That(result.Run.Charts.Count(c => c != null), Is.EqualTo(enabled ? 1 : 3));
            File.WriteAllText(Path.Combine(Output, "dan-" + (enabled ? "on" : "off") + "-results.json"),
                JsonConvert.SerializeObject(new { good = result.Songs.Select(s=>s.Good), score = result.Songs.Select(s=>s.Score),
                    result.MaxCombo, result.Verdict, records = result.Records.Select(r => r.Inputs.Count) }, Formatting.Indented));
        }

        static List<(string name, ProfilerRecorder recorder)> StartGcRecorders()
        {
            var handles = new List<ProfilerRecorderHandle>();
            ProfilerRecorderHandle.GetAvailable(handles);
            var records = new List<(string,ProfilerRecorder)>();
            foreach (var handle in handles)
            {
                var desc = ProfilerRecorderHandle.GetDescription(handle);
                if (desc.Name == "GC.Alloc" || !(desc.Name.StartsWith("GC.") || desc.Name.Contains("GarbageCollect"))) continue;
                if (desc.UnitType != Unity.Profiling.ProfilerMarkerDataUnit.TimeNanoseconds) continue;
                records.Add((desc.Name, new ProfilerRecorder(handle, 2000, ProfilerRecorderOptions.Default | ProfilerRecorderOptions.StartImmediately)));
            }
            File.WriteAllText(Path.Combine(Output,"gc-markers.json"), JsonConvert.SerializeObject(records.Select(r=>r.Item1)));
            return records;
        }
        static object StopGcRecorders(List<(string name, ProfilerRecorder recorder)> records)
        {
            var output = new Dictionary<string,object>();
            foreach (var entry in records)
            {
                var recorder = entry.recorder;
                recorder.Stop();
                var samples = recorder.ToArray();
                output[entry.name] = new { milliseconds = samples.Sum(s=>(double)s.Value)/1000000, occurrences = samples.Sum(s=>s.Count) };
                recorder.Dispose();
            }
            return output;
        }

        static void WriteCapture(string label, Dictionary<string,long> beginMemory, Dictionary<string,long> endMemory, int collections, object globalGc, object result)
        {
            string prefix = Path.Combine(Output, label);
            Assert.That(ProfilerDriver.SaveProfile(prefix + ".raw"), Is.True);
            var csv = new System.Text.StringBuilder("frame,ms,gcAllocBytes,gcMs,targetPracticeBytes,targetDanCheckBytes,targetDanViewBytes\n");
            var stacks = new Dictionary<string, (long bytes, int count, string stack)>();
            var methods = new Dictionary<ulong,string>();
            var callstack = new List<ulong>();
            var gcMarkers = new Dictionary<string,double>();
            long total = 0, practice = 0, danCheck = 0, danView = 0; double gcMs = 0;
            int frames = 0; var frameMs = new List<double>();
            var markerInfo = new List<UnityEditor.Profiling.FrameDataView.MarkerInfo>();
            var gcIds = new Dictionary<int,string>();
            using (var first = ProfilerDriver.GetRawFrameDataView(ProfilerDriver.firstFrameIndex,0))
            {
                first.GetMarkers(markerInfo);
                foreach (var marker in markerInfo)
                    if (marker.name.StartsWith("GC.") && marker.name != "GC.Alloc" || marker.name.Contains("GarbageCollect"))
                        gcIds[marker.id] = marker.name;
            }
            for (int f = ProfilerDriver.firstFrameIndex; f <= ProfilerDriver.lastFrameIndex; f++)
            using (var data = ProfilerDriver.GetRawFrameDataView(f,0))
            {
                if (!data.valid) continue;
                long bytes = 0, p = 0, dc = 0, dv = 0; double pause = 0;
                int allocId = data.GetMarkerId("GC.Alloc");
                for (int i = 0; i < data.sampleCount; i++)
                {
                    int markerId = data.GetSampleMarkerId(i);
                    if (gcIds.TryGetValue(markerId, out string name))
                    {
                        double duration = data.GetSampleTimeMs(i);
                        gcMarkers[name] = (gcMarkers.TryGetValue(name, out var v) ? v : 0) + duration;
                        if (name == "GC.Collect" || name == "GarbageCollectIncremental") pause += duration;
                    }
                    if (markerId != allocId) continue;
                    long size = data.GetSampleMetadataCount(i) > 0 ? data.GetSampleMetadataAsLong(i,0) : 0;
                    bytes += size;
                    data.GetSampleCallstack(i,callstack);
                    var lines = new List<string>(callstack.Count);
                    foreach (ulong address in callstack)
                    {
                        if (!methods.TryGetValue(address, out var method))
                            methods[address] = method = data.ResolveMethodInfo(address).methodName ?? "";
                        lines.Add(method);
                    }
                    string stack = string.Join("\n", lines);
                    string key = stack.Contains("PracticeProgress.MeasureAt") ? "PracticeProgress.MeasureAt"
                        : stack.Contains("DanExamView..ctor") || stack.Contains("DanProgress.View") ? "DanProgress.View"
                        : stack.Contains("DanProgress.Check") || stack.Contains("DanProgress.Update(") ? "DanProgress.Check" : null;
                    if (key == null) continue;
                    if (key == "PracticeProgress.MeasureAt") p += size;
                    if (key == "DanProgress.Check") dc += size;
                    if (key == "DanProgress.View") dv += size;
                    var old = stacks.TryGetValue(key, out var prior) ? prior : default;
                    stacks[key] = (old.bytes + size, old.count + 1, old.stack ?? stack);
                }
                frames++; total += bytes; practice += p; danCheck += dc; danView += dv; gcMs += pause;
                frameMs.Add(data.frameTimeMs);
                csv.AppendFormat(CultureInfo.InvariantCulture, "{0},{1:F5},{2},{3:F6},{4},{5},{6}\n",f,data.frameTimeMs,bytes,pause,p,dc,dv);
            }
            frameMs.Sort();
            File.WriteAllText(prefix + ".csv", csv.ToString());
            File.WriteAllText(prefix + ".json", JsonConvert.SerializeObject(new {
                label, frames, totalGcAllocBytes = total, gcAllocPerFrame = frames > 0 ? (double)total/frames : 0,
                practiceBytes = practice, danCheckBytes = danCheck, danViewBytes = danView,
                gcPauseMs = gcMs, collections, gcMarkers, globalGc,
                frameP50Ms = frames > 0 ? frameMs[frames/2] : 0,
                frameP99Ms = frames > 0 ? frameMs[Math.Min(frames-1,(int)(frames*.99))] : 0,
                beginMemory, endMemory, result,
                stacks = stacks.ToDictionary(k=>k.Key,k=>new { k.Value.bytes,k.Value.count,k.Value.stack })
            }, Formatting.Indented));
        }
    }
}
#endif
