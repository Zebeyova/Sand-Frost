using System;
using System.Collections.Generic;
using UnityEngine;

namespace Base
{
    public class GlobalMessage
    {
        public static GlobalMessage Instance { get; } = new GlobalMessage();
        private readonly Dictionary<Type, Delegate> _handlers = new();

        public void Subscribe<T>(Action<T> handler)
        {
            var type = typeof(T);

            if (_handlers.TryGetValue(type, out var @delegate))
                _handlers[type] = Delegate.Combine(@delegate, handler);
            else _handlers[type] = handler;
        }

        public void Unsubscribe<T>(Action<T> handler)
        {
            var type = typeof(T);

            if (!_handlers.TryGetValue(type, out var @delegate)) return;
            var result = Delegate.Remove(@delegate, handler);

            if (result == null) _handlers.Remove(type);
            else _handlers[type] = result;
        }

        public void Publish<T>(T message)
        {
            if (_handlers.TryGetValue(typeof(T), out var handler)) ((Action<T>)handler).Invoke(message);
        }
    }

    public sealed class GetGameObject
    {
        private GameObject[] Player { get; }

        public GetGameObject(params GameObject[] player)
        {
            Player = player;
        }
    }

    public sealed class EnvironmentReadyMessage
    {
        public GameObject Player { get; }

        public EnvironmentReadyMessage(GameObject player)
        {
            Player = player;
        }
    }

    public sealed class GetObjInGround
    {
        public GameObject Obj { get; }
        public bool InGround { get; }

        public GetObjInGround(GameObject obj, bool inGround)
        {
            Obj = obj;
            InGround = inGround;
        }
    }
}
