import java.util.Random;

public class MinFinderJava {
    private static int[] array;
    private static volatile int globalMin;
    private static volatile int globalMinIndex;
    private static final Object lock = new Object();
    
    static class FinderThread extends Thread {
        private int startIdx;
        private int endIdx;
        private int threadId;
        
        public FinderThread(int id, int start, int end) {
            this.threadId = id;
            this.startIdx = start;
            this.endIdx = end;
        }
        
        @Override
        public void run() {
            int localMin = array[startIdx];
            int localMinIndex = startIdx;
            
            for (int i = startIdx + 1; i <= endIdx; i++) {
                if (array[i] < localMin) {
                    localMin = array[i];
                    localMinIndex = i;
                }
            }
            
            System.out.printf("Thread %d: local min = %d at index %d%n", 
                              threadId, localMin, localMinIndex);
            
            synchronized (lock) {
                if (localMin < globalMin) {
                    globalMin = localMin;
                    globalMinIndex = localMinIndex;
                    System.out.printf("Thread %d: updated global min!%n", threadId);
                }
            }
        }
    }
    
    public static void main(String[] args) {
        int arraySize = 1000000;
        int numThreads = 2;
        
        System.out.println("=== Java Min Finder ===");
        System.out.printf("Array size: %d, Threads: %d%n", arraySize, numThreads);
        
        Random rand = new Random();
        array = new int[arraySize];
        for (int i = 0; i < arraySize; i++) {
            array[i] = rand.nextInt(20001) - 10000;
        }
        
        int negativePos = rand.nextInt(arraySize);
        array[negativePos] = -1 - rand.nextInt(5000);
        System.out.printf("Negative element (%d) at position %d%n", 
                         array[negativePos], negativePos);
        
        globalMin = array[0];
        globalMinIndex = 0;
        
        int chunkSize = arraySize / numThreads;
        FinderThread[] threads = new FinderThread[numThreads];
        
        long startTime = System.currentTimeMillis();
        
        for (int i = 0; i < numThreads; i++) {
            int start = i * chunkSize;
            int end = (i == numThreads - 1) ? arraySize - 1 : (i + 1) * chunkSize - 1;
            threads[i] = new FinderThread(i + 1, start, end);
            threads[i].start();
        }
        
        for (FinderThread t : threads) {
            try {
                t.join();
            } catch (InterruptedException e) {
                e.printStackTrace();
            }
        }
        
        long endTime = System.currentTimeMillis();
        
        System.out.println("\n=== RESULT ===");
        System.out.printf("Minimum element: %d%n", globalMin);
        System.out.printf("Index: %d%n", globalMinIndex);
        System.out.printf("Execution time: %d ms%n", endTime - startTime);
    }
}