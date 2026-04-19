using System;
using System.Threading;
using System.Diagnostics;

class MinFinderCSharp
{
    private static int[] array;
    private static int globalMin;
    private static int globalMinIndex;
    private static readonly object lockObj = new object();

    class FinderThread
    {
        private int startIdx;
        private int endIdx;
        private int threadId;
        private Thread thread;

        public FinderThread(int id, int start, int end)
        {
            this.threadId = id;
            this.startIdx = start;
            this.endIdx = end;
            thread = new Thread(Run);
        }

        public void Start() => thread.Start();
        public void Join() => thread.Join();

        private void Run()
        {
            int localMin = array[startIdx];
            int localMinIndex = startIdx;

            for (int i = startIdx + 1; i <= endIdx; i++)
            {
                if (array[i] < localMin)
                {
                    localMin = array[i];
                    localMinIndex = i;
                }
            }

            Console.WriteLine($"Thread {threadId}: local min = {localMin} at index {localMinIndex}");

            lock (lockObj)
            {
                if (localMin < globalMin)
                {
                    globalMin = localMin;
                    globalMinIndex = localMinIndex;
                    Console.WriteLine($"Thread {threadId}: updated global min!");
                }
            }
        }
    }

    static void Main()
    {
        int arraySize = 1000000;
        int numThreads = 2;

        Console.WriteLine("=== C# Min Finder ===");
        Console.WriteLine($"Array size: {arraySize}, Threads: {numThreads}");

        Random rand = new Random();
        array = new int[arraySize];
        for (int i = 0; i < arraySize; i++)
        {
            array[i] = rand.Next(-10000, 10001);
        }

        int negativePos = rand.Next(arraySize);
        array[negativePos] = -1 - rand.Next(5000);
        Console.WriteLine($"Negative element ({array[negativePos]}) at position {negativePos}");

        globalMin = array[0];
        globalMinIndex = 0;

        int chunkSize = arraySize / numThreads;
        var threads = new FinderThread[numThreads];

        Stopwatch sw = Stopwatch.StartNew();

        for (int i = 0; i < numThreads; i++)
        {
            int start = i * chunkSize;
            int end = (i == numThreads - 1) ? arraySize - 1 : (i + 1) * chunkSize - 1;
            threads[i] = new FinderThread(i + 1, start, end);
            threads[i].Start();
        }

        foreach (var t in threads)
        {
            t.Join();
        }

        sw.Stop();

        Console.WriteLine("\n=== RESULT ===");
        Console.WriteLine($"Minimum element: {globalMin}");
        Console.WriteLine($"Index: {globalMinIndex}");
        Console.WriteLine($"Execution time: {sw.ElapsedMilliseconds} ms");
    }
}