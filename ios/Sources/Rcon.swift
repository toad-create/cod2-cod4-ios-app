import Foundation
import Darwin

enum RconError: Error {
    case resolve, socket, send
}

/// Quake3-style UDP RCON, as used by CoD2 and CoD4. Blocking: call off the main thread.
enum Rcon {
    static let queue = DispatchQueue(label: "rcon")

    /// Returns the server's text reply (empty if nothing arrived).
    static func send(host: String, port: Int, password: String, command: String) throws -> String {
        var hints = addrinfo()
        hints.ai_family = AF_UNSPEC
        hints.ai_socktype = SOCK_DGRAM
        var info: UnsafeMutablePointer<addrinfo>?
        guard getaddrinfo(host, String(port), &hints, &info) == 0, let addr = info else {
            throw RconError.resolve
        }
        defer { freeaddrinfo(info) }

        let fd = socket(addr.pointee.ai_family, addr.pointee.ai_socktype, addr.pointee.ai_protocol)
        guard fd >= 0 else { throw RconError.socket }
        defer { close(fd) }

        var timeout = timeval(tv_sec: 1, tv_usec: 500_000)
        setsockopt(fd, SOL_SOCKET, SO_RCVTIMEO, &timeout, socklen_t(MemoryLayout<timeval>.size))
        guard connect(fd, addr.pointee.ai_addr, addr.pointee.ai_addrlen) == 0 else {
            throw RconError.socket
        }

        var payload: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF]
        let text = "rcon \(password) \(command)"
        payload += Array(text.data(using: .isoLatin1, allowLossyConversion: true) ?? Data())
        guard Darwin.send(fd, payload, payload.count, 0) == payload.count else {
            throw RconError.send
        }

        let header: [UInt8] = [0xFF, 0xFF, 0xFF, 0xFF] + Array("print".utf8)
        var reply = ""
        var buffer = [UInt8](repeating: 0, count: 4096)
        while true {
            let n = recv(fd, &buffer, buffer.count, 0)
            if n <= 0 { break }
            var bytes = buffer[0..<n]
            if bytes.starts(with: header) {
                bytes = bytes.dropFirst(header.count)
                if bytes.first == 0x0A { bytes = bytes.dropFirst() }
            }
            reply += String(bytes: bytes, encoding: .isoLatin1) ?? ""
        }
        // strip CoD colour codes (^0 - ^9)
        return reply.replacingOccurrences(of: "\\^[0-9]", with: "", options: .regularExpression)
    }
}
