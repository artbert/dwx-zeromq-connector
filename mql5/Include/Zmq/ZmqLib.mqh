//+------------------------------------------------------------------+
//|                                                       ZmqLib.mqh |
//|                                   Direct libzmq binding for MQL5 |
//|                                          Copyright 2026, artbert |
//|                                       https://github.com/artbert |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, artbert"
#property link "https://github.com/artbert"
#property strict

#ifdef __MQL5__
#define __X64__
#endif

#ifdef __X64__
#define intptr_t long
#define size_t ulong
#else
#define intptr_t int
#define size_t uint
#endif

#ifdef _DEBUG // This macro exists exclusively during compilation in debug mode
#define DebugPrintIf(cond, text) \
  if (cond)                      \
  Print("DEBUG: ", text)
#else
#define DebugPrintIf(cond, text) // In production mode, this command is ignored
#endif

// --- libzmq options ---
#define ZMQ_PAIR 0
#define ZMQ_PUB 1
#define ZMQ_SUB 2
#define ZMQ_REQ 3
#define ZMQ_REP 4
#define ZMQ_DEALER 5
#define ZMQ_ROUTER 6
#define ZMQ_PULL 7
#define ZMQ_PUSH 8

// --- socket options ---
#define ZMQ_LINGER 17
#define ZMQ_SNDHWM 23
#define ZMQ_RCVHWM 24
#define ZMQ_BLOCKY 70

// --- send/rec options ---
#define ZMQ_DONTWAIT 1
#define ZMQ_SNDMORE 2

// --- Aligned zmq_msg_t structure for 64-bit platform ---
struct zmq_msg_t
{
  uchar _[64]; // In libzmq v4.x, zmq_msg_t has a size of 64 bytes
};

// --- Imports from system libraries and DLLs ---
// --- memcpy is from the standard C/C++ library (more Linux/Wine friendly)
#import "msvcrt.dll"
size_t memcpy(uchar &hpv_dest[], intptr_t hpv_source, size_t cb_copy);
size_t memcpy(intptr_t hpv_dest, const uchar &hpv_source[], size_t cb_copy);
#import

#import "libzmq.dll"
// Context
intptr_t zmq_ctx_new(void);
int zmq_ctx_term(intptr_t context);
int zmq_ctx_set(intptr_t context, int option, int optval);

// Socket
intptr_t zmq_socket(intptr_t context, int type);
int zmq_close(intptr_t socket);
int zmq_setsockopt(intptr_t s, int option, const int &optval, size_t optvallen);
int zmq_bind(intptr_t s, const char &addr[]);
int zmq_unbind(intptr_t s, const char &addr[]);
int zmq_connect(intptr_t s, const char &addr[]);
int zmq_disconnect(intptr_t s, const char &addr[]);
int zmq_send(intptr_t socket, const uchar &buf[], size_t len, int flags);
int zmq_send(intptr_t socket, const MqlTick &buf[], size_t len, int flags);
int zmq_send(intptr_t socket, const MqlRates &buf[], size_t len, int flags);

// Messages
int zmq_msg_init(zmq_msg_t &msg);
int zmq_msg_init_size(zmq_msg_t &msg, size_t size);
int zmq_msg_close(zmq_msg_t &msg);
intptr_t zmq_msg_data(zmq_msg_t &msg);
size_t zmq_msg_size(zmq_msg_t &msg);
int zmq_msg_send(zmq_msg_t &msg, intptr_t s, int flags);
int zmq_msg_recv(zmq_msg_t &msg, intptr_t s, int flags);
#import

//+------------------------------------------------------------------+
//| ZeroMQ message wrapper                                           |
//| The beginning of the CZmqMsg class object address points         |
//| to the beginning of the zmq_msg_t structure.                     |
//| When libzmq receives a pointer to this object (this),            |
//| it manipulates only the first 64 bytes of this object.           |
//+------------------------------------------------------------------+
struct CZmqMsg : zmq_msg_t
{
public:
  CZmqMsg();
  CZmqMsg(size_t size);
  CZmqMsg(string text);
  CZmqMsg(const uchar &in_data[]);
  ~CZmqMsg();

  void GetData(uchar &out_data[]);
  bool SetData(const uchar &in_data[]);
  string GetString();
  bool SetString(string text);
  size_t Size();
};

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqMsg::CZmqMsg()
{
  zmq_msg_init(this);
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqMsg::CZmqMsg(size_t size)
{
  bool cond = zmq_msg_init_size(this, size) != 0;
  DebugPrintIf(cond, "Failed to init msg of size: " + IntegerToString(size));
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqMsg::CZmqMsg(string text)
{
  SetString(text);
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqMsg::CZmqMsg(const uchar &in_data[])
{
  SetData(in_data);
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqMsg::~CZmqMsg()
{
  bool cond = zmq_msg_close(this) != 0;
  DebugPrintIf(cond, "Failed to close msg");
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
size_t CZmqMsg::Size()
{
  return zmq_msg_size(this);
}

//+------------------------------------------------------------------+
//| Retrieving message content into a byte array                     |
//+------------------------------------------------------------------+
void CZmqMsg::GetData(uchar &out_data[])
{
  size_t size = zmq_msg_size(this);
  ArrayResize(out_data, (int)size);
  if (size > 0)
  {
    intptr_t ptr = zmq_msg_data(this);
    memcpy(out_data, ptr, size);
  }
}

//+------------------------------------------------------------------+
//| Setting content from a byte array                                |
//+------------------------------------------------------------------+
bool CZmqMsg::SetData(const uchar &in_data[])
{
  int len = ArraySize(in_data);

  if (zmq_msg_init_size(this, (size_t)len) != 0)
  {
    return false;
  }

  if (len > 0)
  {
    intptr_t ptr = zmq_msg_data(this);
    memcpy(ptr, in_data, (size_t)len);
  }
  return true;
}

//+------------------------------------------------------------------+
//| Retrieving message content as a String                           |
//+------------------------------------------------------------------+
string CZmqMsg::GetString()
{
  uchar data[];
  GetData(data);
  return CharArrayToString(data, 0, WHOLE_ARRAY, CP_UTF8);
}

//+------------------------------------------------------------------+
//| Setting content from a string                                    |
//+------------------------------------------------------------------+
bool CZmqMsg::SetString(string text)
{
  uchar data[];
  int len = StringToCharArray(text, data, 0, WHOLE_ARRAY, CP_UTF8);
  // StringToCharArray adds a null-terminator at the end – usually we omit it in ZMQ
  if (len > 0 && data[len - 1] == 0)
    len--;

  if (zmq_msg_init_size(this, (size_t)len) != 0)
  {
    return false;
  }

  if (len > 0)
  {
    intptr_t ptr = zmq_msg_data(this);
    memcpy(ptr, data, (size_t)len);
  }
  return true;
}

//+------------------------------------------------------------------+
//| Shared context manager in the MetaTrader process                 |
//+------------------------------------------------------------------+
class CZmqContext
{
private:
  static intptr_t s_context;
  static string s_ctx_name;

  // Auxiliary mutex lock based on GlobalVariableTemp
  static bool Lock(string mutex_name, int timeout_ms = 1000);
  static void Unlock(string mutex_name);

public:
  // Setting the ZMQ_BLOCKY option for the context
  static bool SetBlocky(intptr_t ctx_ptr, bool blocky);
  static intptr_t Acquire(string context_name = "ZMQ_DEFAULT_CTX", bool blocky = false);
  static void Release(string context_name = "ZMQ_DEFAULT_CTX");
};

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool CZmqContext::Lock(string mutex_name, int timeout_ms /* = 1000 */)
{
  uint start = GetTickCount();
  while (GetTickCount() - start < (uint)timeout_ms)
  {
    if (GlobalVariableTemp(mutex_name))
      if (GlobalVariableSet(mutex_name, 1.0) != 0)
        return true;
    Sleep(5);
  }
  return false;
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CZmqContext::Unlock(string mutex_name)
{
  GlobalVariableTemp(mutex_name);
  GlobalVariableDel(mutex_name);
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool CZmqContext::SetBlocky(intptr_t ctx_ptr, bool blocky)
{
  if (ctx_ptr == 0)
    return false;
  return zmq_ctx_set(ctx_ptr, ZMQ_BLOCKY, blocky ? 1 : 0) == 0;
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
intptr_t CZmqContext::Acquire(string context_name /* = "ZMQ_DEFAULT_CTX" */, bool blocky /* = false */)
{
  string mutex = "ZMQ_MUTEX_" + context_name;
  string ref_cnt_var = "ZMQ_REF_" + context_name;
  string ptr_var = "ZMQ_PTR_" + context_name;

  if (!Lock(mutex))
    return 0;

  intptr_t ctx_ptr = 0;
  GlobalVariableTemp(ref_cnt_var);
  GlobalVariableTemp(ptr_var);

  double refs = 0;
  GlobalVariableGet(ref_cnt_var, refs);

  if (refs <= 0)
  {
    // Creating a new context
    ctx_ptr = zmq_ctx_new();
    if (ctx_ptr != 0)
    {
      // ZMQ_BLOCKY configuration (by default we set it to false for safe context termination in MT5)
      SetBlocky(ctx_ptr, blocky);
      GlobalVariableSet(ref_cnt_var, 1.0);
      GlobalVariableSet(ptr_var, (double)ctx_ptr);
    }
  }
  else
  {
    // Fetching the existing context and increasing its number of references
    double ptr_val = 0;
    GlobalVariableGet(ptr_var, ptr_val);
    ctx_ptr = (intptr_t)ptr_val;
    GlobalVariableSet(ref_cnt_var, refs + 1.0);
  }

  Unlock(mutex);
  return ctx_ptr;
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void CZmqContext::Release(string context_name /* = "ZMQ_DEFAULT_CTX" */)
{
  string mutex = "ZMQ_MUTEX_" + context_name;
  string ref_cnt_var = "ZMQ_REF_" + context_name;
  string ptr_var = "ZMQ_PTR_" + context_name;

  if (!Lock(mutex))
    return;

  GlobalVariableTemp(ref_cnt_var);
  GlobalVariableTemp(ptr_var);

  double refs = 0;
  GlobalVariableGet(ref_cnt_var, refs);

  long current_refs = (long)MathRound(refs);
  if (current_refs > 1)
  {
    // Other threads still exist, so we only decrease the counter
    GlobalVariableSet(ref_cnt_var, (double)(current_refs - 1));
  }
  else if (current_refs <= 1 && current_refs > 0)
  {
    // This was the last thread (or due to an error, the value dropped below 1). We destroy the context
    double ptr_val = 0;
    GlobalVariableGet(ptr_var, ptr_val);
    intptr_t ctx_ptr = (intptr_t)ptr_val;

    if (ctx_ptr != 0)
    {
      bool cond = zmq_ctx_term(ctx_ptr) != 0;
      DebugPrintIf(cond, "Failed to destroy context");
    }

    // Cleaning up process variables
    GlobalVariableDel(ref_cnt_var);
    GlobalVariableDel(ptr_var);
  }

  Unlock(mutex);
}
// Initialization of static members
intptr_t CZmqContext::s_context = 0;
string CZmqContext::s_ctx_name = "";

//+------------------------------------------------------------------+
//| Base class for Sockets                                           |
//+------------------------------------------------------------------+
class CZmqSocket
{
private:
  template <typename T>
  bool SendInternal(const T &buf[], int flags, const int len = -1);

protected:
  intptr_t m_socket;
  string m_ctx_name;

public:
  CZmqSocket(int type, string context_name = "ZMQ_DEFAULT_CTX", bool blocky = false);
  ~CZmqSocket();
  bool IsValid() const;
  bool SetSendHighWaterMark(int count);
  bool SetRecvHighWaterMark(int count);
  bool SetLinger(int ms);
  bool Bind(string address);
  bool Unbind(string address);
  bool Connect(string address);
  bool Disconnect(string address);
  bool Send(const uchar &buf[], bool dont_wait = false, const int len = -1);
  bool Send(CZmqMsg &msg, bool dont_wait = false);
  bool Send(const MqlTick &buf[], bool dont_wait = false, const int len = -1);
  bool Send(const MqlRates &buf[], bool dont_wait = false, const int len = -1);
  bool SendMore(const uchar &buf[], bool dont_wait = false, const int len = -1);
  bool SendMore(CZmqMsg &msg, bool dont_wait = false);
  bool SendMore(const MqlTick &buf[], bool dont_wait = false, const int len = -1);
  bool SendMore(const MqlRates &buf[], bool dont_wait = false, const int len = -1);
  bool Recv(CZmqMsg &msg, bool dont_wait = false);
};

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqSocket::CZmqSocket(int type,
                       string context_name /*= "ZMQ_DEFAULT_CTX" */,
                       bool blocky /* = false */) : m_socket(0),
                                                    m_ctx_name(context_name)
{
  intptr_t ctx = CZmqContext::Acquire(m_ctx_name, blocky);
  if (ctx != 0)
  {
    m_socket = zmq_socket(ctx, type);
  }
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
CZmqSocket::~CZmqSocket()
{
  if (m_socket != 0)
  {
    bool cond = zmq_close(m_socket) != 0;
    DebugPrintIf(cond, StringFormat("Failed to close socket %d", m_socket));
    m_socket = 0;
  }
  CZmqContext::Release(m_ctx_name);
}

//+------------------------------------------------------------------+
//| Sends a typed array buffer over the socket up to len elements    |
//+------------------------------------------------------------------+
template <typename T>
bool CZmqSocket::SendInternal(const T &buf[], int flags,
                              const int len /* = -1 */)
{
  int buf_size = ArraySize(buf);
  int count = (len < 0 || len > buf_size) ? buf_size : len;

  if (count > 0)
  {
    return zmq_send(m_socket, buf, (size_t)count * sizeof(T), flags) >= 0;
  }

  return (false);
}

//+------------------------------------------------------------------+
//| Returns true if the underlying ZeroMQ socket handle is valid     |
//+------------------------------------------------------------------+
bool CZmqSocket::IsValid() const
{
  return m_socket != 0;
}

//+------------------------------------------------------------------+
//| Sets the maximum number of queued outgoing messages (ZMQ_SNDHWM) |
//+------------------------------------------------------------------+
bool CZmqSocket::SetSendHighWaterMark(int count)
{
  return zmq_setsockopt(m_socket, ZMQ_SNDHWM, count, sizeof(int)) == 0;
}

//+------------------------------------------------------------------+
//| Sets the maximum number of queued incoming messages (ZMQ_RCVHWM) |
//+------------------------------------------------------------------+
bool CZmqSocket::SetRecvHighWaterMark(int count)
{
  return zmq_setsockopt(m_socket, ZMQ_RCVHWM, count, sizeof(int)) == 0;
}

//+------------------------------------------------------------------+
//| Sets the socket linger period in milliseconds (ZMQ_LINGER)       |
//+------------------------------------------------------------------+
bool CZmqSocket::SetLinger(int ms)
{
  return zmq_setsockopt(m_socket, ZMQ_LINGER, ms, sizeof(int)) == 0;
}

//+------------------------------------------------------------------+
//| Binds the socket to a local ZeroMQ endpoint address              |
//+------------------------------------------------------------------+
bool CZmqSocket::Bind(string address)
{
  char addr[];
  StringToCharArray(address, addr, 0, WHOLE_ARRAY, CP_UTF8);
  return zmq_bind(m_socket, addr) == 0;
}

//+------------------------------------------------------------------+
//| Unbinds the socket from a local ZeroMQ endpoint address          |
//+------------------------------------------------------------------+
bool CZmqSocket::Unbind(string address)
{
  char addr[];
  StringToCharArray(address, addr, 0, WHOLE_ARRAY, CP_UTF8);
  return zmq_unbind(m_socket, addr) == 0;
}

//+------------------------------------------------------------------+
//| Connects the socket to a remote ZeroMQ endpoint address          |
//+------------------------------------------------------------------+
bool CZmqSocket::Connect(string address)
{
  char addr[];
  StringToCharArray(address, addr, 0, WHOLE_ARRAY, CP_UTF8);
  return zmq_connect(m_socket, addr) == 0;
}

//+------------------------------------------------------------------+
//| Disconnects the socket from a remote ZeroMQ endpoint address     |
//+------------------------------------------------------------------+
bool CZmqSocket::Disconnect(string address)
{
  char addr[];
  StringToCharArray(address, addr, 0, WHOLE_ARRAY, CP_UTF8);
  return zmq_disconnect(m_socket, addr) == 0;
}

//+------------------------------------------------------------------+
//| Sends a ZeroMQ message object over the socket                    |
//+------------------------------------------------------------------+
bool CZmqSocket::Send(CZmqMsg &msg, bool dont_wait /* = false */)
{
  return zmq_msg_send(msg, m_socket, dont_wait ? ZMQ_DONTWAIT : 0) >= 0;
}

//+------------------------------------------------------------------+
//| Sends a byte array buffer over the socket                        |
//+------------------------------------------------------------------+
bool CZmqSocket::Send(const uchar &buf[],
                      bool dont_wait /* = false */,
                      const int len /* = -1 */)
{
  return SendInternal(buf, dont_wait ? ZMQ_DONTWAIT : 0, len);
}

//+------------------------------------------------------------------+
//| Sends an MqlTick array over the socket                           |
//+------------------------------------------------------------------+
bool CZmqSocket::Send(const MqlTick &buf[],
                      bool dont_wait /* = false */,
                      const int len /* = -1 */)
{
  return SendInternal(buf, dont_wait ? ZMQ_DONTWAIT : 0, len);
}

//+------------------------------------------------------------------+
//| Sends an MqlRates array over the socket                          |
//+------------------------------------------------------------------+
bool CZmqSocket::Send(const MqlRates &buf[],
                      bool dont_wait /* = false */,
                      const int len /* = -1 */)
{
  return SendInternal(buf, dont_wait ? ZMQ_DONTWAIT : 0, len);
}

//+------------------------------------------------------------------+
//| Sends a ZeroMQ message object as part of a multipart frame       |
//+------------------------------------------------------------------+
bool CZmqSocket::SendMore(CZmqMsg &msg, bool dont_wait /* = false */)
{
  int flags = ZMQ_SNDMORE;
  if (dont_wait)
    flags |= ZMQ_DONTWAIT;
  return zmq_msg_send(msg, m_socket, flags) >= 0;
}

//+------------------------------------------------------------------+
//| Sends a byte array buffer as part of a multipart frame           |
//+------------------------------------------------------------------+
bool CZmqSocket::SendMore(const uchar &buf[],
                          bool dont_wait /* = false */,
                          const int len /* = -1 */)
{
  return SendInternal(buf, ZMQ_SNDMORE | (dont_wait ? ZMQ_DONTWAIT : 0), len);
}

//+------------------------------------------------------------------+
//| Sends an MqlTick array as part of a multipart frame              |
//+------------------------------------------------------------------+
bool CZmqSocket::SendMore(const MqlTick &buf[],
                          bool dont_wait /* = false */,
                          const int len /* = -1 */)
{
  return SendInternal(buf, ZMQ_SNDMORE | (dont_wait ? ZMQ_DONTWAIT : 0), len);
}

//+------------------------------------------------------------------+
//| Sends an MqlRates array as part of a multipart frame             |
//+------------------------------------------------------------------+
bool CZmqSocket::SendMore(const MqlRates &buf[],
                          bool dont_wait /* = false */,
                          const int len /* = -1 */)
{
  return SendInternal(buf, ZMQ_SNDMORE | (dont_wait ? ZMQ_DONTWAIT : 0), len);
}

//+------------------------------------------------------------------+
//| Receives a ZeroMQ message object from the socket                 |
//+------------------------------------------------------------------+
bool CZmqSocket::Recv(CZmqMsg &msg, bool dont_wait /* = false */)
{
  return zmq_msg_recv(msg, m_socket, dont_wait ? ZMQ_DONTWAIT : 0) >= 0;
}
//+------------------------------------------------------------------+
