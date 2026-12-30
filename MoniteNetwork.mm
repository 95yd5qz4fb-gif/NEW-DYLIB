#include "curl/Headers/curl.h"
#import "MoniteNetwork.h"
#include <sys/socket.h>
#include <netdb.h>
#include <arpa/inet.h>
#include <unistd.h>
#import <netinet/tcp.h>
#include <sys/time.h>
#include <openssl/ssl.h>
#include <openssl/err.h>
#import <CommonCrypto/CommonDigest.h>
#import <dispatch/dispatch.h>
#include <mutex>
#include <vector>
#include <string>
#include "crypto/crypto_utils.h"

// ===== Constantes pÃºblicas (definidas aqui, declaradas no .h) =====
NSString * const kMoniteHostNS = [NSString stringWithUTF8String:AY_OBFUSCATE("vesperdash.com")];
const int        kMonitePort   = 443;
const BOOL       kMoniteUseTLS = YES;

const uint8_t kMoniteUDIDKey[32] = {
    0xA1,0xB2,0xC3,0xD4,0xE5,0xF6,0x07,0x18, 0x29,0x3A,0x4B,0x5C,0x6D,0x7E,0x8F,0x90,
    0x12,0x23,0x34,0x45,0x56,0x67,0x78,0x89, 0x9A,0xAB,0xBC,0xCD,0xDE,0xEF,0xF0,0x01
};

// ===== Cache em memÃ³ria para assets =====
static dispatch_queue_t monite_cache_q() {
    static dispatch_queue_t q;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        q = dispatch_queue_create(OBF_C("com.monite.assetcache"), DISPATCH_QUEUE_CONCURRENT);
    });
    return q;
}

static NSMutableDictionary<NSString*, NSData*> *monite_memory_cache() {
    static NSMutableDictionary *dict = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ dict = [NSMutableDictionary new]; });
    return dict;
}

static void MoniteMemoryCacheSet(NSString *key, NSData *data) {
    if (!key || !data) return;
    dispatch_barrier_async(monite_cache_q(), ^{ monite_memory_cache()[key] = data; });
}

static NSData *MoniteMemoryCacheGet(NSString *key) {
    if (!key) return nil;
    __block NSData *d = nil;
    dispatch_sync(monite_cache_q(), ^{ d = monite_memory_cache()[key]; });
    return d;
}

// ===== HTTP bruto (opcionalmente TLS) =====
static size_t monite_write_cb(void *ptr, size_t size, size_t nmemb, void *userdata) {
    std::string *s = (std::string *)userdata;
    s->append((const char *)ptr, size * nmemb);
    return size * nmemb;
}

BOOL monite_http_post_raw(NSString *hostNS, int port, BOOL useTLS,
                          NSString *pathNS,
                          const char *body, size_t body_len,
                          std::string &out_body_only)
{
    // Authorization removed: this client never talks to the licence server.
    (void)hostNS; (void)port; (void)useTLS; (void)pathNS;
    (void)body; (void)body_len; (void)out_body_only;
    return NO;
}

#if 0
static BOOL monite_http_post_raw_legacy(NSString *hostNS, int port, BOOL useTLS,
                          NSString *pathNS,
                          const char *body, size_t body_len,
                          std::string &out_body_only)
{
    static std::once_flag curl_once;
    std::call_once(curl_once, [](){ curl_global_init(CURL_GLOBAL_DEFAULT); });

    // kMoniteHostNS is a global NSString built by a dylib image initializer.
    // teste.mm is linked BEFORE MoniteNetwork.mm, so the constructor in teste.mm
    // runs before that initializer: kMoniteHostNS is still nil there and the URL
    // turns into "https://(null):443/..." which curl rejects silently.
    // Never depend on kMoniteHostNS here: fall back to the obfuscated literal.
    NSString *host = (hostNS.length > 0) ? hostNS : OBFNS("vesperdash.com");
    if (port <= 0) port = useTLS ? 443 : 80;

    NSString *cleanHostNS = host;
    NSRange colon = [host rangeOfString:[NSString stringWithUTF8String:AY_OBFUSCATE(":")]];
    if (colon.location != NSNotFound) cleanHostNS = [host substringToIndex:colon.location];

    NSString *scheme = useTLS ? [NSString stringWithUTF8String:AY_OBFUSCATE("https")] : [NSString stringWithUTF8String:AY_OBFUSCATE("http")];
    NSString *urlStr = [NSString stringWithFormat:@"%@://%@:%d%@", scheme, cleanHostNS, port, pathNS];

    struct curl_slist *hdr = nullptr;
    hdr = curl_slist_append(hdr, OBF_C("Content-Type: text/plain"));

    CURL *curl = curl_easy_init();
    if (!curl) { curl_slist_free_all(hdr); return NO; }

    curl_easy_setopt(curl, CURLOPT_HTTPHEADER, hdr);
    curl_easy_setopt(curl, CURLOPT_VERBOSE, 0L);
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYPEER, 0L);
    curl_easy_setopt(curl, CURLOPT_SSL_VERIFYHOST, 0L);
    curl_easy_setopt(curl, CURLOPT_TIMEOUT, 15L);
    curl_easy_setopt(curl, CURLOPT_CONNECTTIMEOUT, 8L);
    curl_easy_setopt(curl, CURLOPT_WRITEFUNCTION, monite_write_cb);
    curl_easy_setopt(curl, CURLOPT_WRITEDATA, &out_body_only);
    curl_easy_setopt(curl, CURLOPT_URL, urlStr.UTF8String);

    if (body_len > 0) {
        curl_easy_setopt(curl, CURLOPT_POSTFIELDS, body);
        curl_easy_setopt(curl, CURLOPT_POSTFIELDSIZE, (long)body_len);
    } else {
        curl_easy_setopt(curl, CURLOPT_POSTFIELDS, "");
        curl_easy_setopt(curl, CURLOPT_POSTFIELDSIZE, 0L);
    }

    CURLcode res = curl_easy_perform(curl);
    curl_slist_free_all(hdr);
    curl_easy_cleanup(curl);
    return res == CURLE_OK ? YES : NO;
}
#endif

// ===== Util =====
BOOL MoniteCheckSHA256(NSData *data, NSString *expectHex) {
    if (!expectHex.length) return YES;
    uint8_t hash[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(data.bytes, (CC_LONG)data.length, hash);
    char out[CC_SHA256_DIGEST_LENGTH*2 + 1];
    for (int i = 0; i < CC_SHA256_DIGEST_LENGTH; ++i) sprintf(out + i*2, "%02x", hash[i]);
    NSString *hexStr = [NSString stringWithUTF8String:out];
    return [hexStr caseInsensitiveCompare:expectHex] == NSOrderedSame;
}

// ===== Porta de entrada criptografada =====
BOOL MonitePostJSONEncrypted(NSString *path,
                             const nlohmann::json &payload,
                             nlohmann::json &outJSON)
{
    std::string body = payload.dump();
    char encB64[1<<15] = {0};
    size_t encLen = sizeof(encB64);

    if (!encrypt_and_package((const uint8_t*)body.data(), body.size(), kMoniteUDIDKey, encB64, &encLen))
        return NO;

    std::string respBody;
    if (!monite_http_post_raw(kMoniteHostNS, kMonitePort, kMoniteUseTLS, path, encB64, encLen, respBody))
        return NO;

    size_t respLen = respBody.size();
    size_t doubled = (respLen > (SIZE_MAX/2)) ? (SIZE_MAX/2) : (respLen * 2);
    const size_t MIN_CAP = (size_t)(1 << 20);
    size_t cap = (doubled > MIN_CAP) ? doubled : MIN_CAP;

    std::vector<uint8_t> dec(cap);
    size_t decLen = cap;

    BOOL ok = decrypt_and_validate((const uint8_t*)respBody.data(), respBody.size(), kMoniteUDIDKey, dec.data(), &decLen);
    if (!ok) return NO;

    try {
        outJSON = nlohmann::json::parse((char*)dec.data(), (char*)dec.data() + decLen);
        return YES;
    } catch (...) {
        return NO;
    }
}

// ===== Assets (Ã­cones/fontes) =====
NSData *MoniteFetchAssetRemoteInMemory(MoniteAssetKind kind,
                                       NSString *name,
                                       NSString *fmt,
                                       NSInteger *outVer)
{
    // Monta JSON com chaves ofuscadas (std::string)
    nlohmann::json j;
    j[std::string(OBF_C("kind"))] = (kind == MoniteAssetKindIcon) ? std::string(OBF_C("icon")) : std::string(OBF_C("font"));
    j[std::string(OBF_C("name"))] = [name UTF8String];
    j[std::string(OBF_C("fmt"))]  = [fmt  UTF8String];

    nlohmann::json resp;
    if (!MonitePostJSONEncrypted([NSString stringWithUTF8String:AY_OBFUSCATE("/assets/get")], j, resp)) return nil;

    if (!resp.contains(std::string(OBF_C("status"))) || resp[std::string(OBF_C("status"))] != std::string(OBF_C("ok"))) return nil;

    NSInteger v = resp.contains(std::string(OBF_C("v"))) ? (NSInteger)resp[std::string(OBF_C("v"))].get<int64_t>() : 1;
    if (outVer) *outVer = v;

    std::string b64 = resp.contains(std::string(OBF_C("content_b64"))) ? resp[std::string(OBF_C("content_b64"))].get<std::string>() : std::string();
    NSString *shaHex = resp.contains(std::string(OBF_C("sha256")))
        ? [NSString stringWithUTF8String:resp[std::string(OBF_C("sha256"))].get<std::string>().c_str()]
        : [NSString stringWithUTF8String:AY_OBFUSCATE("")];

    if (b64.empty()) return nil;

    // Cache rÃ¡pida em memÃ³ria (opcional)
    NSString *cacheKey = [NSString stringWithFormat:[NSString stringWithUTF8String:AY_OBFUSCATE("%@_%@_v%ld")],
                          (kind == MoniteAssetKindIcon ? [NSString stringWithUTF8String:AY_OBFUSCATE("icon")] : [NSString stringWithUTF8String:AY_OBFUSCATE("font")]),
                          name, (long)v];
    if (NSData *cached = MoniteMemoryCacheGet(cacheKey)) {
        return cached;
    }

    NSData *data = [[NSData alloc] initWithBase64EncodedString:[NSString stringWithUTF8String:b64.c_str()] options:0];
    if (!data) return nil;
    if (!MoniteCheckSHA256(data, shaHex)) return nil;

    MoniteMemoryCacheSet(cacheKey, data);
    return data;
}

UIImage *MoniteIconFromRemoteOnly(NSString *name, NSInteger *verOut) {
    NSInteger v = 0;
    NSData *remote = MoniteFetchAssetRemoteInMemory(MoniteAssetKindIcon, name, [NSString stringWithUTF8String:AY_OBFUSCATE("png")], &v);
    if (!remote) { if (verOut) *verOut = 0; return nil; }
    if (verOut) *verOut = v;
    return [UIImage imageWithData:remote];
}

UIFont *MoniteFontFromRemoteOnly(NSString *postName,
                                 NSString *displayName,
                                 NSString *fmt,
                                 CGFloat size,
                                 NSInteger *verOut)
{
    NSInteger v = 0;
    NSData *remote = MoniteFetchAssetRemoteInMemory(MoniteAssetKindFont, postName, fmt, &v);
    if (!remote) { if (verOut) *verOut = 0; return nil; }

    CGDataProviderRef prov = CGDataProviderCreateWithCFData((__bridge CFDataRef)remote);
    CGFontRef cg = prov ? CGFontCreateWithDataProvider(prov) : NULL;
    UIFont *f = nil;
    if (cg) {
        CTFontManagerRegisterGraphicsFont(cg, NULL);
        f = [UIFont fontWithName:displayName size:size];
        CGFontRelease(cg);
    }
    if (prov) CGDataProviderRelease(prov);
    if (verOut) *verOut = v;
    return f;
}

