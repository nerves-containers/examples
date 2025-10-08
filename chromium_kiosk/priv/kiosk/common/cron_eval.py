#!/usr/bin/env python3
import sys
import time
from croniter import croniter
from datetime import datetime

def get_last_trigger(cron_expr):
    # Get current time
    now = datetime.now()
    
    # Create cron iterator
    cron = croniter(cron_expr, now)
    
    # Get the last trigger time
    last_trigger = cron.get_prev(datetime)
    
    # Return timestamp for comparison
    return last_trigger.timestamp()

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: cron_eval.py 'cron_expression'")
        sys.exit(1)
    
    cron_expr = sys.argv[1]
    try:
        last_trigger = get_last_trigger(cron_expr)
        print(int(last_trigger))
    except Exception as e:
        print(f"Error evaluating cron expression: {e}", file=sys.stderr)
        sys.exit(1) 