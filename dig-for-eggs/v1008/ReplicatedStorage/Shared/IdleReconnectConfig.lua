return table.freeze({
	RemoteName = "IdleReconnect",
	IdleSeconds = 1020,
	ActivityReportSeconds = 15,
	WatchdogSeconds = 1,
	RetrySeconds = 10,
	FloodRetrySeconds = 20,
	TeleportTimeoutSeconds = 30,
	MaxAttempts = 4,
	TeleportKind = "DigAHoleIdleReconnect",
	TeleportVersion = 1,
	ResumeCheckpointSeconds = 10,
	RestartReceiptSeconds = 600,
	RestartSampleSeconds = 60,
	RestartLookupAttempts = 6,
	RestartLookupDelay = 1,
	RestartWriteAttempts = 3
})