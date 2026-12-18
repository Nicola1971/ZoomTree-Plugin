/**
 * ZoomTree
 *
 * Zoom evolution resource tree
 *
 * @author    Nicola Lambathakis http://www.tattoocms.it/
 * @category    plugin
 * @version    2.0.3
 * @license	 http://www.gnu.org/copyleft/gpl.html GNU Public License (GPL)
 * @internal    @events OnManagerTreePrerender
 * @internal    @properties &zoomElements= Zoom Elements In Tree:;list;yes,no;yes &minVal= Min value of range:;string;1 &maxVal= Max value of range:;string;2 &rVal= Value of range:;string;1 &Step= Range step:;string;0.05 &showResetButton= Show Reset Button:;list;yes,no;yes &showSize= Show Font Size:;list;yes,no;yes &marginBottom= Margin from Bottom:;string;0px
 * @internal    @installset base
 * @internal    @modx_category Admin
 **/
$e = &$modx->event;
if ($e->name !== 'OnManagerTreePrerender') {
    return;
}

$minVal          = isset($minVal) ? (float) $minVal : 1;
$maxVal          = isset($maxVal) ? (float) $maxVal : 2;
$rVal            = isset($rVal) ? (float) $rVal : 1;
$Step            = isset($Step) ? (float) $Step : 0.05;
$showResetButton = isset($showResetButton) ? $showResetButton : 'yes';
$showSize        = isset($showSize) ? $showSize : 'yes';
$zoomElements    = isset($zoomElements) ? $zoomElements : 'yes';
$marginBottom    = isset($marginBottom) ? $marginBottom : '0px';
$marginBottom    = preg_match('/^\d+(\.\d+)?(px|em|rem|%)?$/', trim($marginBottom)) ? trim($marginBottom) : '0px';
if ($Step <= 0) {
    $Step = 0.05;
}

$cfg = json_encode([
    'min'  => $minVal,
    'max'  => $maxVal,
    'def'  => $rVal,
    'step' => $Step,
    'key'  => 'my_evo_TfontSize',
]);

$ResetButton = '';
if ($showResetButton == 'yes') {
    $ResetButton = '<button type="button" class="zt-btn zt-reset" title="Reset"><svg viewBox="0 0 24 24" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M3 12a9 9 0 1 0 3-6.7"/><path d="M3 4v5h5"/></svg></button>';
}
// ElementsInTree usa dimensioni fisse (13px per le voci, 0.8125rem per i titoli delle categorie):
// le moltiplichiamo per il fattore di zoom
$ElementsCss = '';
if ($zoomElements == 'yes') {
    $ElementsCss = '#tree .eltree { font-size: calc(13px * var(--zt-zoom, 1)) !important; }
#tree #treePane .panel-title { font-size: calc(0.8125rem * var(--zt-zoom, 1)) !important; }';
}

$TextSize = '';
if ($showSize == 'yes') {
    $TextSize = '<span class="zt-size"></span>';
}

$output = <<<HTML
<style>
.zoomtree {
    position: absolute; left: 0; right: 0; bottom: {$marginBottom}; z-index: 10;
    display: flex; align-items: center; gap: .35rem;
    height: 30px; padding: 0 .5rem;
    background: #dfdfdf; border-top: 1px solid #cfd2d6; color: #555;
    font-size: 12px; line-height: 1; white-space: nowrap;
    opacity: .7; transition: opacity .2s;
}
.zoomtree:hover, .zoomtree:focus-within { opacity: 1; }
.zoomtree .zt-btn {
    display: inline-flex; align-items: center; justify-content: center;
    min-width: 22px; height: 22px; padding: 0 4px;
    border: 0; border-radius: 3px; background: transparent; color: inherit;
    font-family: Georgia, serif; font-weight: bold; cursor: pointer;
}
.zoomtree .zt-btn:hover { background: rgba(0,0,0,.08); color: #000; }
.zoomtree .zt-minus { font-size: 10px; }
.zoomtree .zt-plus { font-size: 15px; }
.zoomtree .rangeTree { flex: 1 1 auto; min-width: 40px; height: 4px; margin: 0; cursor: pointer; accent-color: #3c79c4; }
.zoomtree .zt-size { min-width: 3.2em; text-align: right; font-variant-numeric: tabular-nums; }
{$ElementsCss}
.zt-scroll::after { content: ''; display: block; clear: both; height: var(--zt-pad, 50px); }
.dark .zoomtree, .darkness .zoomtree { background: #2a2d33; border-top-color: #33363d; color: #a9a9a9; }
.dark .zoomtree .zt-btn:hover, .darkness .zoomtree .zt-btn:hover { background: #3a3e45; color: #fff; }
</style>
<div class="zoomtree">
    <button type="button" class="zt-btn zt-minus" title="-">A</button>
    <input class="rangeTree" type="range" value="{$rVal}" min="{$minVal}" max="{$maxVal}" step="{$Step}">
    <button type="button" class="zt-btn zt-plus" title="+">A</button>
    {$TextSize}
    {$ResetButton}
</div>
<script>
jQuery(function (jq) {
    var cfg = {$cfg};
    // Evo 1.4: #treeRoot - Evo 3.x: #treeRoot0 (solo la radice: i sotto-nodi .treeRoot ereditano)
    var tree = jq('#treeRoot, #treeRoot0');
    var bar = jq('.zoomtree');
    var range = bar.find('.rangeTree');

    // fuori da #treeHolder la barra non scorre insieme all'albero
    if (jq('#tree').length) {
        bar.appendTo('#tree');
    }

    function clamp(v) {
        v = parseFloat(v);
        if (isNaN(v)) v = cfg.def;
        return Math.min(cfg.max, Math.max(cfg.min, v));
    }

    function apply(v, save) {
        v = clamp(v);
        tree.css('font-size', v + 'em');
        treeBox.style.setProperty('--zt-zoom', v);
        range.val(v);
        bar.find('.zt-size').text(Math.round(v * 100) + '%');
        if (save) {
            try { localStorage.setItem(cfg.key, v); } catch (err) {}
        }
    }

    // Spazio in fondo a ogni contenitore che scorre dentro l'albero (albero risorse, schede e pannelli di ElementsInTree),
    // calcolato in modo che l'ultimo elemento possa sempre salire sopra la barra.
    var treeBox = document.getElementById('tree') || document.body;
    function pad(el) {
        if (!el || el === bar[0] || !treeBox.contains(el)) return;
        var h = bar.outerHeight() + parseFloat(bar.css('bottom') || 0) + 10;
        if (el.offsetParent !== null) {
            var gap = el.getBoundingClientRect().bottom - bar[0].getBoundingClientRect().top;
            h = Math.max(0, gap) + 10;
        }
        el.classList.add('zt-scroll');
        el.style.setProperty('--zt-pad', Math.ceil(h) + 'px');
    }
    function padAll() {
        jq('#treeHolder, #tabDoc > div, #tree .tab-page .panel-group .panel').each(function () {
            var oy = window.getComputedStyle(this).overflowY;
            if (oy === 'auto' || oy === 'scroll') pad(this);
        });
    }
    padAll();
    setTimeout(padAll, 800);
    jq(window).on('resize', padAll);
    // qualsiasi altro contenitore che scorre riceve lo spazio al primo scroll
    treeBox.addEventListener('scroll', function (ev) { pad(ev.target); }, true);
    treeBox.addEventListener('click', function () { setTimeout(padAll, 50); }, true);

    var saved = null;
    try { saved = localStorage.getItem(cfg.key); } catch (err) {}
    apply(saved !== null ? saved : cfg.def, false);

    range.on('input change', function () { apply(this.value, true); });
    bar.find('.zt-minus').on('click', function () { apply(clamp(range.val()) - cfg.step * 2, true); });
    bar.find('.zt-plus').on('click', function () { apply(clamp(range.val()) + cfg.step * 2, true); });
    bar.find('.zt-reset').on('click', function () {
        try { localStorage.removeItem(cfg.key); } catch (err) {}
        apply(cfg.def, false);
    });
});
</script>
HTML;

$e->output($output);
return;
?>