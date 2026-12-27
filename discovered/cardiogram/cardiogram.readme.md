# cardiogram

Answers performance questions about Android from [Perfetto](https://perfetto.dev) traces. Written in
[Blood](https://github.com/anomalyco/blood). Its numbers are compared with those of `trace_processor`, Perfetto's own
tool.

Work in progress. So far it prints what a trace holds as tables with tabs between the columns:

```sh
blood build cardiogram.main -o cardiogram
./cardiogram table slices app.pftrace
```

```
start	duration	depth	name	track	owner	track_name
186974991852731	17565939	0	bindApplication	thread_execution	22750	-
186975009436431	29580628	0	activityStart	thread_execution	22750	-
```

The tables are `processes`, `threads`, `slices`, `counters`, `sched` and `states`. Times are in nanoseconds, and a
duration of -1 means that the end is not in the trace.

What is left out of an answer is told on the error output, with a count: damaged parts, events whose time is not
known, and kinds of events that are not supported. The exit code is 0 when there is an answer, 1 when the file cannot
be read, and 2 for wrong usage.

## Comparison with trace_processor

```sh
compare/fetch.sh   # downloads sample traces of Perfetto and trace_processor
compare/run.sh     # prints every table with both programs and compares the rows
```

`compare/SHA256SUMS` lists the traces, which must give the same rows in every table. `compare/trace.sh app.pftrace`
does the same for a trace of your own.

## Known gaps

- Events that apps write with the Perfetto SDK are not read. Chrome's traces are made of them. Processes and threads
  that only such events name are missing too.
- System calls, kernel functions, logs, heap dumps and CPU samples are not read, nor are processes and threads that
  only they name.
- Events of some drivers, such as those of clocks, interrupts and storage, are not read.
- Only some kinds of counters and tracks are read. The files in `compare/` list them.
- Only the main machine is read from a trace of several, such as a phone with a virtual machine.
- Old text traces (systrace) are refused.
