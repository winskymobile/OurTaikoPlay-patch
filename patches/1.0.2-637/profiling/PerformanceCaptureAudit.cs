using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using UnityEditorInternal;
using Newtonsoft.Json;

namespace OurTaiko.Editor
{
    public static class PerformanceCaptureAudit
    {
        public static void Run()
        {
            var settings = typeof(ProfilerDriver).Assembly.GetType("UnityEditor.Profiling.ProfilerUserSettings").GetProperty("frameCount");
            ProfilerDriver.enabled = false;
            settings.SetValue(null,2000);
            var output = new Dictionary<string,string>();
            var frames = new List<ulong>();
            foreach (string label in new[]{"practice-off-3","dan-off-3"})
            {
                if (!ProfilerDriver.LoadProfile(Path.GetFullPath("TestResults/profiler/"+label+".raw"),false))
                    throw new Exception("Profile load failed: "+label);
                var names = new Dictionary<ulong,string>();
                for(int f=ProfilerDriver.firstFrameIndex;f<=Math.Min(ProfilerDriver.lastFrameIndex,ProfilerDriver.firstFrameIndex+30);f++)
                using(var data=ProfilerDriver.GetRawFrameDataView(f,0))
                {
                    if(!data.valid) continue;
                    int allocId=data.GetMarkerId("GC.Alloc");
                    for(int i=0;i<data.sampleCount;i++)
                    {
                        if(data.GetSampleMarkerId(i)!=allocId)continue;
                        data.GetSampleCallstack(i,frames);
                        var stack=new List<string>();
                        foreach(ulong address in frames){if(!names.TryGetValue(address,out string name))names[address]=name=data.ResolveMethodInfo(address).methodName??"";stack.Add(name);}
                        string text=string.Join("\n",stack);
                        foreach(string key in new[]{"PracticeProgress.MeasureAtLegacy", "DanProgress.Check", "DanProgress.View"})
                            if(text.Contains(key)&&!output.ContainsKey(key))output.Add(key,text);
                    }
                }
            }
            File.WriteAllText("TestResults/profiler/callstack-audit.json", JsonConvert.SerializeObject(output,Formatting.Indented));
            if(output.Count!=3)throw new Exception("Missing expected allocation callstack; see callstack-audit.json");
            ProfilerDriver.ClearAllFrames();
            ProfilerDriver.memoryRecordMode=ProfilerMemoryRecordMode.None;
            ProfilerDriver.profileEditor=false;
            settings.SetValue(null,300);
            UnityEngine.Debug.Log("Performance callstack audit complete; profiler preferences restored.");
        }
    }
}
