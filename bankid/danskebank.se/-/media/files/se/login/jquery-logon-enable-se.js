var trackingNames = {
    "pbmobid": " - Logon Menu - Hembanken Mobilt BankID",
    "pbkortid": " - Logon Menu - Hembanken BankID på fil eller kort",
    "pbkodbox": " - Logon Menu - Hembanken Kodbox",
    "bbonline": " - Logon Menu - eSafeID",
	"bbdistrict": " - Logon Menu - District",
    "bbmobid": " - Logon Menu - Hembanken Företag Mobilt BankID",
    "bbkortid": " - Logon Menu - Hembanken Företag BankID på fil eller kort",
    "bbkodbox": " - Logon Menu - Hembanken Företag Kodbox",
    "bbdsmobid": " - Logon Menu - Digital signering Mobilt BankID",
    "bbdskortid": " - Logon Menu - Digital signering BankID på fil eller kort",
	 "bbauditorse": " - Logon Menu - Revisorportal",
	 "bbcemmse": " - Logon Menu - CorporateExpenseManager",
    "bbonetrader": " - Logon Menu - OneTrader",
    "myndighet": " - Logon Menu - Myndighet",
	"bbbankid": " - Logon Menu - BankID"
};

var loginGotoPage = {
    "pb": "/privat/kundservice",
    "bb": "/foretag/kundservice",
    "my": "/myndighet/startsida-myndighet"
};

var toggleIDs = {
    "bbhembank": "bbhembankdrop",
    "bbds": "bbdsdrop",
	"pbds": "pbdsdrop",
	"bbbdistrict": "bbbdistrictdropdown",
	"bbbonline" : "bbonlinedropdown"
};

function collapseAll(speed, except) {
    except = except || '';
    for (var x in toggleIDs) {
        if (x != except) {
            jQuery('#' + toggleIDs[x]).hide(speed);
        }
    }
};

function toggleMenu(id) {
    if (jQuery('#' + toggleIDs[id]).is(':visible')) {
        jQuery('#' + toggleIDs[id]).hide(500);
    } else {
        jQuery('#' + toggleIDs[id]).show(500);
        collapseAll(500, id);
    }
};

jQuery(window).load(function ($) {
    collapseAll(0);
});

jQuery(document).ready(function ($) {
    $('#loginPopup a').click(function () {
        var clickID = $(this).attr('id');
        if (trackingNames[clickID] !== undefined) {
            SetCookie("history_login", clickID, 365);
            DB.track(trackingNames[clickID]);
            var patt = new RegExp("(?:bmobid|bkortid|kodbox|online|trader|myndighet|district)");
            if (patt.test(clickID)) {
                var mainSection = clickID.substring(0, 2);
                var loginPath = loginGotoPage[mainSection];
                location.href = 'https://' + location.hostname + loginPath + '?n-login=' + clickID;
            }
        } else {
            for (var x in toggleIDs) {
                if (clickID == x) {
                    toggleMenu(clickID);
                    break;
                }
            }
        }
    });
});

function netLogonParam(id, dl) {
    if (trackingNames[id] !== undefined) {
        DB.track(trackingNames[id].split(' Menu ').join(' Function '));
        var mainSection = id.substring(0, 2);
        var loginPath = loginGotoPage[mainSection];
        var dlParm = (dl ? ('&DL=' + dl) : '');
        var logonUrl = 'https://' + location.hostname + loginPath + '?n-login=' + id + dlParm;
        location.assign(logonUrl);
    }
}

function SetCookie(c_name, value, exdays) {
    var exdate = new Date();
    exdate.setDate(exdate.getDate() + exdays);
    var c_value = escape(value) + ((exdays == null) ? "" : "; expires=" + exdate.toUTCString());
    document.cookie = c_name + "=" + c_value + "; path=/";
}


