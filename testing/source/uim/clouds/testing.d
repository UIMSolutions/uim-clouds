module uim.clouds.testing;

import uim.clouds.core : ObjectStore;

/// Single-threaded test fixture. No persistence or authorization.
final class MemoryObjectStore : ObjectStore
{
    private ubyte[][string] objects;

    override void put(string key, const(ubyte)[] data)
    {
        objects[key] = data.dup;
    }

    override bool tryRead(string key, out ubyte[] data)
    {
        auto value = key in objects;
        if (value is null)
            return false;
        data = (*value).dup;
        return true;
    }

    override bool remove(string key)
    {
        return objects.remove(key);
    }
}

unittest
{
    ObjectStore store = new MemoryObjectStore();
    ObjectStore other = new MemoryObjectStore();
    ubyte[] input = [0, 255];
    store.put("A/01", input);
    input[0] = 42;
    ubyte[] result;
    assert(store.tryRead("A/01", result) && result[0] == 0);
    result[1] = 0;
    assert(store.tryRead("A/01", result) && result[1] == 255);
    assert(!other.tryRead("A/01", result) && result is null);
    assert(!store.tryRead("a/01", result));
    store.put("A/01", null);
    assert(store.tryRead("A/01", result) && result.length == 0);
    assert(store.remove("A/01"));
    assert(!store.remove("A/01"));
    assert(!store.tryRead("A/01", result));
}
