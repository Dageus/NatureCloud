package main

import (
	"math"
	"sync"
	"time"
)

type EC2Instance struct {
	ID             string
	ActiveRequests int64
	EwmaLatency    float64
	LastUpdate     time.Time
	mu             sync.RWMutex
}

// UpdateLatency adjusts the EWMA using a time-decay formula
func (inst *EC2Instance) UpdateLatency(rtt time.Duration) {
	inst.mu.Lock()
	defer inst.mu.Unlock()

	now := time.Now()
	// If it's the first measurement, initialize the metric
	if inst.EwmaLatency == 0 {
		inst.EwmaLatency = float64(rtt.Milliseconds())
		inst.LastUpdate = now
		return
	}

	// Calculate decay based on time passed since last request finished
	// This ensures long periods of silence don't anchor old spikes
	timePassed := now.Sub(inst.LastUpdate).Seconds()
	tau := 10.0 // Tau is the window constant (e.g., 10 seconds decay window)
	alpha := 1.0 - math.Exp(-timePassed/tau)

	currentLatency := float64(rtt.Milliseconds())
	inst.EwmaLatency = (alpha * currentLatency) + ((1.0 - alpha) * inst.EwmaLatency)
	inst.LastUpdate = now
}

// GetVirtualLatency calculates the Peak EWMA value for P2C comparison
func (inst *EC2Instance) GetVirtualLatency() float64 {
	inst.mu.RLock()
	defer inst.mu.RUnlock()

	// Penalty multiplier for active outstanding requests
	active := float64(inst.ActiveRequests)
	return inst.EwmaLatency * (active + 1.0)
}
