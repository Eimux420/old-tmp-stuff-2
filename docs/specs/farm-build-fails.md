# A farm that can't be built

Branch `farm-build-fails`, from `order-1`. It comes from the review of `opening`.

When an error stopped the building of a farm, that farm never got ready. Everybody on the server kept waiting for it, and
no other farm could get the plot.

Now `buildOrSendOut` catches the error, for a farm that comes and for one that comes back. The server's log says which
farm it was and why. The owner is sent out with "Sorry, your farm could not be set up. Please join again." Then their
farm closes as it does whenever somebody leaves: what stands of it goes away, and the next farm gets the plot.

Nothing of the farm gets lost by it. `ItemServerService` leaves everything in the record that it has not put out yet.

Nobody knows a saved farm that causes this. The specs try it with a build that throws. It was not tried in Studio.

## Chosen while the developer slept

- **The owner goes, and not everybody.** Their guests can play on the next farm.
- **There is no second try on the same server.** The same record would most likely fail the same way.
