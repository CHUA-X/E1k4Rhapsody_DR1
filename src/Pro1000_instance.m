/*
 * Pro1000 kernel-server instance stub (DR1 native build).
 * kern_server_types.h is unusable here: it needs kern/queue.h, absent
 * from the DR1 CD. Repeat the two typedefs it provides (layout is a
 * plain pointer), matching the VMXNet project's established approach.
 */
#import <driverkit/IODevice.h>

typedef struct kern_server_var	kern_server_var_t;
typedef kern_server_var_t *	kern_server_t;

kern_server_t Pro1000_instance;

@interface Pro1000KernelServerInstance : Object
{}
+ (kern_server_t *)kernelServerInstance;
@end

@implementation Pro1000KernelServerInstance
+ (kern_server_t *)kernelServerInstance
{
        return &Pro1000_instance;
}
@end

@interface Pro1000Version : IODevice
{}
+ (int)driverKitVersionForPro1000;
@end

@implementation Pro1000Version
+ (int)driverKitVersionForPro1000
{
        return IO_DRIVERKIT_VERSION;
}
@end
