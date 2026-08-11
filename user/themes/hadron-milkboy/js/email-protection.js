/**
 * Anti-Spam Email Link Protection & Security Enforcer System
 * Protects email addresses against automated web crawlers and enforces rel="noopener noreferrer" on target="_blank" links.
 */
(function() {
    'use strict';

    function decodeBase64(str) {
        try {
            return atob(str);
        } catch (e) {
            return str;
        }
    }

    function protectEmailLinks() {
        // 1. Process explicit protected email elements
        var protectedLinks = document.querySelectorAll('a.protected-email, [data-protected-email]');
        protectedLinks.forEach(function(link) {
            var u = link.getAttribute('data-u') || link.getAttribute('data-user');
            var d = link.getAttribute('data-d') || link.getAttribute('data-domain');
            
            if (u && d) {
                var user = u.indexOf('=') !== -1 ? decodeBase64(u) : u;
                var domain = d.indexOf('=') !== -1 ? decodeBase64(d) : d;
                var fullEmail = user + '@' + domain;

                var activateLink = function() {
                    link.href = 'mailto:' + fullEmail;
                };

                link.addEventListener('mouseenter', activateLink, { once: true });
                link.addEventListener('touchstart', activateLink, { once: true });
                link.addEventListener('focus', activateLink, { once: true });
                link.addEventListener('click', activateLink);
            }
        });

        // 2. Automatically obfuscate standard plain-text mailto: links in DOM
        var mailtoLinks = document.querySelectorAll('a[href^="mailto:"]');
        mailtoLinks.forEach(function(link) {
            var href = link.getAttribute('href');
            var rawEmail = href.replace('mailto:', '');
            var parts = rawEmail.split('@');
            if (parts.length === 2) {
                var u = btoa(parts[0]);
                var d = btoa(parts[1]);
                link.setAttribute('data-u', u);
                link.setAttribute('data-d', d);
                link.removeAttribute('href');
                link.classList.add('protected-email');

                var activateLink = function() {
                    link.href = 'mailto:' + rawEmail;
                };

                link.addEventListener('mouseenter', activateLink, { once: true });
                link.addEventListener('touchstart', activateLink, { once: true });
                link.addEventListener('focus', activateLink, { once: true });
                link.addEventListener('click', activateLink);
            }
        });

        // 3. Security Hardening: Enforce rel="noopener noreferrer" on all target="_blank" links
        var blankLinks = document.querySelectorAll('a[target="_blank"]');
        blankLinks.forEach(function(link) {
            var rel = link.getAttribute('rel') || '';
            if (rel.indexOf('noopener') === -1) {
                rel = (rel + ' noopener').trim();
            }
            if (rel.indexOf('noreferrer') === -1) {
                rel = (rel + ' noreferrer').trim();
            }
            link.setAttribute('rel', rel);
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', protectEmailLinks);
    } else {
        protectEmailLinks();
    }
})();
