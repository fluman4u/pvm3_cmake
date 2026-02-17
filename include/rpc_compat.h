#ifndef _RPC_COMPAT_H_
#define _RPC_COMPAT_H_

#ifdef __cplusplus
extern "C" {
#endif

#if defined(USEBUILTINXDR)

#include "xdr_types.h"
#include "xdr_xdr.h"

#elif defined(HAVE_TIRPC)

#include <tirpc/rpc/types.h>
#include <tirpc/rpc/xdr.h>

#elif defined(HAVE_RPC)

#include <rpc/types.h>
#include <rpc/xdr.h>

#else

#include "xdr_types.h"
#include "xdr_xdr.h"

#endif

#ifndef TRUE
#define TRUE 1
#endif

#ifndef FALSE
#define FALSE 0
#endif

#ifndef bool_t
typedef int bool_t;
#endif

#ifndef enum_t
typedef int enum_t;
#endif

#ifndef caddr_t
typedef char *caddr_t;
#endif

#ifndef u_int
typedef unsigned int u_int;
#endif

#ifndef u_long
typedef unsigned long u_long;
#endif

#ifndef u_short
typedef unsigned short u_short;
#endif

#ifdef __cplusplus
}
#endif

#endif
