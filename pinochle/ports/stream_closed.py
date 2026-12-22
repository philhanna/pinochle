# Put on a queue in place of an event to end that stream from this side
# (RT-12a).  A queue otherwise only ever carries ``(seq, event)`` pairs, so a
# reader tells the two apart by identity and needs no wrapper type.
STREAM_CLOSED = object()
