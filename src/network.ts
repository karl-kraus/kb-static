import Graph from "graphology";
import forceAtlas2 from "graphology-layout-forceatlas2";
import FA2Layout from "graphology-layout-forceatlas2/worker";

import Sigma from "sigma";
import data from './data/network.json'

const graph = new Graph();

const graph_container = document.getElementById('visContainer')
if (!(graph_container instanceof HTMLElement)) {
    throw new Error("Element #visContainer not found");
}

const colors: Record<string, string> = {
    "year": "#d97706",
    "bibl": "#1d4ed8",
    "author": "#10a633",
    "place": "#9333ea",
    "org": "#db2777"
}
const typeLabels: Record<string, string> = {
    "year": "Jahr",
    "bibl": "Bibliographie",
    "author": "Autor",
    "place": "Ort",
    "org": "Organisation"
}
const forceAtlas2TimeOut = 5000
const allNodesByType = new Map<string, typeof data.nodes>();
for (const node of data.nodes) {
    const existing = allNodesByType.get(node.type) ?? [];
    existing.push(node);
    allNodesByType.set(node.type, existing);
}

graph_container.style.height = "70vh";
graph_container.style.width = "100%";
graph_container.style.position = "relative";

const loadingOverlay = document.createElement("div");
loadingOverlay.classList.add("d-none", "align-items-center", "justify-content-center", "flex-column");
loadingOverlay.style.cssText = "position:absolute;inset:0;z-index:10;background:rgba(255,255,255,0.6);";
loadingOverlay.innerHTML = '<div class="spinner-border" role="status"></div><div class="mt-2">Netzwerk wird aktualisiert …</div>';
graph_container.append(loadingOverlay);

const setLoading = (loading: boolean) => {
    loadingOverlay.classList.toggle("d-none", !loading);
    loadingOverlay.classList.toggle("d-flex", loading);
};
for (const node of data.nodes) {
    if (graph.hasNode(node.id)) continue;
    graph.addNode(node.id, {
        label: node.label,
        x: Math.random(),
        y: Math.random(),
        color: colors[node.type],
        nodeType: node.type,
    });
}

for (const [source, target] of data.edges) {
    if (!graph.hasNode(source) || !graph.hasNode(target)) continue;
    if (graph.hasEdge(source, target)) continue;

    graph.addEdge(source, target, { size: 1, color: "#9ca3af" });
}

const MIN_NODE_SIZE = 3;
const MAX_NODE_SIZE = 14;

const updateNodeSizes = () => {
    if (graph.order === 0) return;

    let minDegree = Infinity;
    let maxDegree = -Infinity;

    graph.forEachNode((node) => {
        const degree = graph.degree(node);
        if (degree < minDegree) minDegree = degree;
        if (degree > maxDegree) maxDegree = degree;
    });

    const degreeRange = maxDegree - minDegree;

    graph.forEachNode((node) => {
        const degree = graph.degree(node);
        const normalized = degreeRange === 0 ? 0.5 : (degree - minDegree) / degreeRange;
        const size = MIN_NODE_SIZE + normalized * (MAX_NODE_SIZE - MIN_NODE_SIZE);
        graph.setNodeAttribute(node, "size", size);
    });
};

updateNodeSizes();

const sensibleSettings = forceAtlas2.inferSettings(graph);
const fa2Layout = new FA2Layout(graph, {
    settings: sensibleSettings,
});
let forceAtlasStopTimer: ReturnType<typeof setTimeout> | null = null;

const rerunForceAtlasLayout = (durationMs = 5000) => {
    if (forceAtlasStopTimer) {
        clearTimeout(forceAtlasStopTimer);
        forceAtlasStopTimer = null;
    }

    if (graph.order === 0) {
        fa2Layout.stop();
        return;
    }

    fa2Layout.start();
    forceAtlasStopTimer = setTimeout(() => {
        fa2Layout.stop();
        forceAtlasStopTimer = null;
    }, durationMs);
};

rerunForceAtlasLayout();
let searchQuery = "";
const searchTypes = new Set<string>(Object.keys(colors));
const matchesSearch = (node: string) => {
    if (!searchTypes.has(graph.getNodeAttribute(node, "nodeType"))) return false;
    const label = graph.getNodeAttribute(node, "label");
    return typeof label === "string" && label.toLowerCase().includes(searchQuery);
};

const renderer = new Sigma(graph, graph_container, {
    nodeReducer: (node, attrs) => {
        if (!searchQuery) return attrs;
        if (matchesSearch(node)) {
            return { ...attrs, highlighted: true, forceLabel: true, zIndex: 1 };
        }
        return { ...attrs, color: "#e5e7eb", label: null, zIndex: 0 };
    },
    edgeReducer: (edge, attrs) => {
        if (!searchQuery) return attrs;
        const [source, target] = graph.extremities(edge);
        if (matchesSearch(source) || matchesSearch(target)) {
            return { ...attrs, color: "#ef4444", size: 2, zIndex: 1 };
        }
        return { ...attrs, color: "#f3f4f6", zIndex: 0 };
    },
});

let legendDiv = document.getElementById("legendDiv");
if (!(legendDiv instanceof HTMLElement)) {
    throw new Error("Element #legendDiv not found");
}

// Legend and search float over the right edge of the graph and fade out to the right
const graphCol = graph_container.parentElement;
graphCol?.classList.replace("col-md-10", "col-md-12");
legendDiv.classList.remove("col-md-2");
legendDiv.style.cssText = "position:absolute;top:0;right:0;z-index:5;width:220px;max-height:100%;overflow-y:auto;padding:0 12px 12px;background:rgba(255,255,255,0.85);border-radius:0 0 0 .5rem;transition:opacity .3s ease,transform .3s ease;";
graph_container.append(legendDiv);

const setLegendVisible = (visible: boolean) => {
    legendDiv.style.opacity = visible ? "1" : "0";
    legendDiv.style.transform = visible ? "translateX(0)" : "translateX(100%)";
    legendDiv.style.pointerEvents = visible ? "auto" : "none";
    legendToggle.textContent = visible ? "Legende ausblenden" : "Legende einblenden";
};

const toolbar = document.createElement("div");
toolbar.style.cssText = "position:absolute;bottom:8px;left:0;right:0;z-index:5;display:flex;gap:6px;justify-content:center;pointer-events:none;";
const fitButton = document.createElement("button");
fitButton.type = "button";
fitButton.classList.add("btn", "btn-sm", "btn-primary");
fitButton.textContent = "Ansicht anpassen";
fitButton.addEventListener("click", () => {
    renderer.getCamera().animatedReset({ duration: 300 });
});
const legendToggle = document.createElement("button");
legendToggle.type = "button";
legendToggle.classList.add("btn", "btn-sm", "btn-primary");
let legendVisible = true;
legendToggle.addEventListener("click", () => {
    legendVisible = !legendVisible;
    setLegendVisible(legendVisible);
});
fitButton.style.pointerEvents = "auto";
legendToggle.style.pointerEvents = "auto";
toolbar.append(fitButton, legendToggle);
graph_container.append(toolbar);
setLegendVisible(true);

const applyTypeVisibility = (type: string, visible: boolean) => {
    const nodesOfType = allNodesByType.get(type) ?? [];

    if (!visible) {
        for (const node of nodesOfType) {
            if (graph.hasNode(node.id)) {
                graph.dropNode(node.id);
            }
        }
        updateNodeSizes();
        rerunForceAtlasLayout(forceAtlas2TimeOut);
        return;
    }

    for (const node of nodesOfType) {
        if (graph.hasNode(node.id)) continue;
        graph.addNode(node.id, {
            label: node.label,
            x: Math.random(),
            y: Math.random(),
            color: colors[node.type],
            nodeType: node.type,
        });
    }

    for (const [source, target] of data.edges) {
        if (!graph.hasNode(source) || !graph.hasNode(target)) continue;
        if (graph.hasEdge(source, target)) continue;
        graph.addEdge(source, target, { size: 1, color: "#9ca3af" });
    }

    updateNodeSizes();
    rerunForceAtlasLayout(forceAtlas2TimeOut);
};

const setTypeVisibility = (type: string, visible: boolean) => {
    setLoading(true);
    // let the browser paint the overlay before the blocking graph update
    requestAnimationFrame(() => setTimeout(() => {
        applyTypeVisibility(type, visible);
        setLoading(false);
    }, 0));
};

for (const [nodeType, nodeColor] of Object.entries(colors)) {
   
        let radioDiv = document.createElement("div");
    legendDiv.append(radioDiv)
    radioDiv.classList.add("form-check", "form-switch")
    let legendInput = document.createElement("input")
    radioDiv.append(legendInput)
    legendInput.classList.add("form-check-input")
    legendInput.type = "checkbox";
    legendInput.id = `input-${nodeType}`
    legendInput.checked = true;
    legendInput.addEventListener("change", () => {
        setTypeVisibility(nodeType, legendInput.checked);
    });

    let legendInputLabel = document.createElement("label")
    radioDiv.append(legendInputLabel)
    legendInputLabel.textContent = typeLabels[nodeType] ?? nodeType
    legendInputLabel.id = `label-input-${nodeType}`
    legendInputLabel.htmlFor = `input-${nodeType}`
    legendInputLabel.style.color = nodeColor

    
    
}

const searchInput = document.createElement("input");
searchInput.type = "search";
searchInput.id = "network-search";
searchInput.placeholder = "Labels durchsuchen …";
searchInput.classList.add("form-control", "mb-3");
searchInput.addEventListener("input", () => {
    searchQuery = searchInput.value.trim().toLowerCase();
    renderer.refresh();
});
legendDiv.append(searchInput);

const searchTypeSelect = document.createElement("select");
searchTypeSelect.multiple = true;
searchTypeSelect.size = Object.keys(colors).length;
searchTypeSelect.id = "network-search-types";
searchTypeSelect.classList.add("form-select", "mb-3");
searchTypeSelect.title = "Knotentypen durchsuchen";
for (const [nodeType, nodeColor] of Object.entries(colors)) {
    const option = document.createElement("option");
    option.value = nodeType;
    option.textContent = typeLabels[nodeType] ?? nodeType;
    option.style.color = nodeColor;
    option.selected = true;
    searchTypeSelect.append(option);
}
searchTypeSelect.addEventListener("change", () => {
    searchTypes.clear();
    for (const option of Array.from(searchTypeSelect.selectedOptions)) searchTypes.add(option.value);
    renderer.refresh();
});
legendDiv.append(searchTypeSelect);

const heading = document.querySelector("h1");
if (heading) {
    heading.classList.add("text-center");
    const downloadLink = document.createElement("a");
    downloadLink.href = URL.createObjectURL(new Blob([JSON.stringify(data)], { type: "application/json" }));
    downloadLink.download = "network.json";
    downloadLink.title = "Netzwerkdaten herunterladen (JSON)";
    downloadLink.classList.add("ms-2", "fs-5");
    downloadLink.innerHTML = '<i class="bi bi-download"></i><span class="visually-hidden">Netzwerkdaten herunterladen</span>';
    heading.append(downloadLink);
}
