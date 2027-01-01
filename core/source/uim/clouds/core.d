module uim.clouds.core;

/// One instance represents one preconfigured storage namespace.
/// Keys are opaque and case sensitive. Missing and empty objects differ.
/// Implementations must propagate operational failures, never report a miss.
interface ObjectStore
{
    /// Store a snapshot, replacing any previous value.
    void put(string key, const(ubyte)[] data);

    /// Return a detached copy. Clear data and return false on a miss.
    bool tryRead(string key, out ubyte[] data);

    /// Return true only if the object existed.
    bool remove(string key);
}
