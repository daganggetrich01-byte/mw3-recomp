// The Steam backend on Apple platforms: none. steam.cpp is desktop Linux and
// Windows (the Steam client's own library, Flatpak process namespaces, pidfd),
// and none of it exists on iOS or macOS. This service never starts, so the
// choice list in service.cpp falls on to lan, as it does where Steam is not
// running.
#include "service.h"

namespace
{
    class NoSteam final : public online::Service
    {
    public:
        bool Start() override { return false; }
        uint64_t LocalId() override { return 0; }
        uint64_t Account() override { return 0; }
        std::string LocalName() override { return {}; }
        bool Send(uint64_t, uint16_t, uint16_t, const void*, size_t) override { return false; }
        bool Broadcast(uint16_t, uint16_t, const void*, size_t) override { return false; }
        bool Receive(uint16_t, online::Datagram&) override { return false; }
    };
}

std::unique_ptr<online::Service> online::MakeSteam() { return std::make_unique<NoSteam>(); }

bool online::EnterSteamNamespace(int& exitCode)
{
    (void)exitCode;
    return true;
}
