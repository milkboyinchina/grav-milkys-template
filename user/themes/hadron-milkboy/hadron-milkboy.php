<?php
namespace Grav\Theme;

use Grav\Common\Grav;
use Twig\TwigFunction;

// Include Hadron base theme PHP class
$hadronPath = __DIR__ . '/../hadron/hadron.php';
if (file_exists($hadronPath)) {
    require_once $hadronPath;
}

class HadronStarter extends Hadron
{
    public static function getSubscribedEvents()
    {
        return array_merge(parent::getSubscribedEvents(), [
            'onTwigLoader' => ['onTwigLoader', 0],
            'onTwigInitialized' => ['onTwigInitialized', 0],
        ]);
    }

    public function onTwigLoader()
    {
        parent::onTwigLoader();

        // Add parent theme namespaces to Twig
        $locator = Grav::instance()['locator'];
        foreach (['hadron', 'quark'] as $themeName) {
            $path = $locator->findResource('themes://' . $themeName);
            if ($path) {
                $this->grav['twig']->addPath($path . DIRECTORY_SEPARATOR . 'templates', $themeName);
            }
        }
    }

    public function onTwigInitialized()
    {
        // Add getenv function to Twig
        $this->grav['twig']->twig()->addFunction(
            new TwigFunction('getenv', function ($varname) {
                $value = getenv($varname);
                if ($value !== false && $value !== null && $value !== '') {
                    return $value;
                }
                return $_ENV[$varname] ?? $_SERVER[$varname] ?? null;
            })
        );
    }
}

