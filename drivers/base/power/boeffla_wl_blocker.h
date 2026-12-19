/*
 * Author: andip71, 01.09.2017
 *
 * Version 1.2.0
 *
 * This software is licensed under the terms of the GNU General Public
 * License version 2, as published by the Free Software Foundation, and
 * may be copied, distributed, and modified under those terms.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 */

#ifndef _BOEFFLA_WL_BLOCKER_H_
#define _BOEFFLA_WL_BLOCKER_H_

#include <linux/rcupdate.h>

#define BOEFFLA_WL_BLOCKER_VERSION	"1.2.0"

#define LIST_WL_DEFAULT				"qcom_rx_wakelock;IPA_CLIENT_APPS_WAN_COAL_CONS;IPA_CLIENT_APPS_WAN_LOW_LAT_CONS;IPA_CLIENT_APPS_LAN_CONS;IPA_WS;DIAG_WS;RMNET_DFC;RMNET_SHS;rmnet_ctl;rmnet_ipa%d;WLAN timeout;WLAN Timer;ccmni_md1;wlan;cmdq_%d_pm_lock;ttyC%d;USB suspend lock;charger suspend wakelock"

/*
 * Fixed sizes keep every declaration a plain integer constant expression (the
 * old code used strlen() of a string literal, which only works as a GNU
 * extension) and leave room for the ';' delimiters used by the matcher.
 */
#define LENGTH_LIST_WL				1024
#define LENGTH_LIST_WL_DEFAULT		512
#define LENGTH_LIST_WL_SEARCH		(LENGTH_LIST_WL + LENGTH_LIST_WL_DEFAULT + 5)

/*
 * The blocker list is a single ';'-delimited string.  It is replaced as a whole
 * from sysfs, so it is published through RCU: the wakelock path runs in atomic
 * context and must not take a sleeping lock.
 */
struct boeffla_wl_list {
	struct rcu_head rcu;
	char text[LENGTH_LIST_WL_SEARCH];
};

extern struct boeffla_wl_list __rcu *boeffla_wl_list;
extern bool wl_blocker_active;
extern bool wl_blocker_debug;

#endif /* _BOEFFLA_WL_BLOCKER_H_ */
