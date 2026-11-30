export interface TimerTask {
  id: string;
  name: string;
  period: number;
  repeats: boolean;
  state: string;
  deadline: number;
  remaining: number;
  count: number;
}

export function createTimerTask(id: string, name: string, period: number, repeats: boolean): TimerTask {
  if (!Number.isFinite(period) || period < 1) throw new Error('Timer period must be positive');
  return { id, name, period, repeats, state: 'idle', deadline: 0, remaining: period, count: 0 };
}

function transition(task: TimerTask, state: string, deadline: number, remaining: number, count: number): TimerTask {
  return { id: task.id, name: task.name, period: task.period, repeats: task.repeats, state, deadline, remaining, count };
}

export function setTaskState(task: TimerTask, action: string, now: number): TimerTask {
  if (action === 'pause' && task.state === 'active') {
    const current = tickTask(task, now);
    return current.state === 'active'
      ? transition(current, 'paused', current.deadline, current.remaining, current.count)
      : current;
  }
  if (action === 'reset') {
    return transition(task, 'idle', 0, task.period, 0);
  }
  if (action === 'start' && task.state !== 'active') {
    const remaining = task.remaining || task.period;
    return transition(task, 'active', now + remaining, remaining, task.state === 'done' ? 0 : task.count);
  }
  return task;
}

export function tickTask(task: TimerTask, now: number): TimerTask {
  if (task.state !== 'active') return task;
  if (task.deadline > now) {
    return transition(task, 'active', task.deadline, task.deadline - now, task.count);
  }
  if (!task.repeats) return transition(task, 'done', task.deadline, 0, 1);
  const cycles = Math.floor((now - task.deadline) / task.period) + 1;
  const deadline = task.deadline + cycles * task.period;
  return transition(task, 'active', deadline, deadline - now, task.count + cycles);
}
