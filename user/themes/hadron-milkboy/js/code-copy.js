document.addEventListener('DOMContentLoaded', function () {
    const codeBlocks = document.querySelectorAll('pre');

    codeBlocks.forEach(function (pre) {
        if (pre.querySelector('.copy-code-btn')) return;

        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'copy-code-btn';
        button.setAttribute('aria-label', 'Copy code snippet to clipboard');
        button.innerHTML = '<i class="fa fa-copy"></i> Copy';

        button.addEventListener('click', function () {
            const code = pre.querySelector('code');
            const textToCopy = code ? code.innerText : pre.innerText;

            if (navigator.clipboard && window.isSecureContext) {
                navigator.clipboard.writeText(textToCopy).then(showSuccess).catch(fallbackCopy);
            } else {
                fallbackCopy();
            }

            function fallbackCopy() {
                const textArea = document.createElement('textarea');
                textArea.value = textToCopy;
                textArea.style.position = 'fixed';
                textArea.style.left = '-9999px';
                document.body.appendChild(textArea);
                textArea.select();
                try {
                    document.execCommand('copy');
                    showSuccess();
                } catch (err) {
                    console.error('Copy failed:', err);
                }
                document.body.removeChild(textArea);
            }

            function showSuccess() {
                button.innerHTML = '<i class="fa fa-check"></i> Copied!';
                button.classList.add('copied');
                setTimeout(function () {
                    button.innerHTML = '<i class="fa fa-copy"></i> Copy';
                    button.classList.remove('copied');
                }, 2000);
            }
        });

        if (getComputedStyle(pre).position === 'static') {
            pre.style.position = 'relative';
        }

        pre.appendChild(button);
    });
});
