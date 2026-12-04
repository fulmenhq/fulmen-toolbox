package main

import "testing"

func TestFixture(t *testing.T) {
	if testing.Short() {
		t.Skip("short mode")
	}
}
