import biblPerAuthors from './data/bibl-per-author.json'
import authorsPerDecade from './data/authors-decade.json'
import biblPerPlaces from './data/bibl-per-place.json'
import biblPerYears from './data/bibl-per-year.json'
import biblPerOrgs from './data/bibl-per-org.json'
import authorGender from './data/author-gender.json'
import Chart from 'chart.js/auto';
import zoomPlugin from 'chartjs-plugin-zoom';

type SimpleChartPayload = {
    labels: Array<string | number>;
    data: number[];
};

type AuthorsPerDecadeSeries = {
    label: string;
    data: number[];
};

type AuthorsPerDecadePayload = {
    labels: number[];
    data: AuthorsPerDecadeSeries[];
};

type ChartPayload = SimpleChartPayload | AuthorsPerDecadePayload;

Chart.register(zoomPlugin);
const container = document.getElementById("chartCanvas");
if (!container) throw new Error("chartCanvas element not found");
const data: Record<string, ChartPayload> = {
    biblPerAuthors,
    biblPerPlaces,
    biblPerYears,
    biblPerOrgs,
    authorsPerDecade,
    authorGender,
};
const titles: Record<string, string> = {
    authorGender: "Geschlechterverteilung der Autor*innen",
    biblPerAuthors: "Anzahl der Texte pro Autor*in",
    biblPerPlaces: "Anzahl der Texte pro Ort",
    biblPerYears: "Anzahl der Texte pro Jahr",
    biblPerOrgs: "Anzahl der Texte pro Verlag",
    authorsPerDecade: "Produktivste Forschende pro Jahrzehnt (Anzahl Publikationen pro Dekade)"
};
const h2_classes = ["text-center", "pt-2"]
const button_classes = ["btn", "btn-outline-primary", "d-block", "mx-auto", "mb-3"]
for (const [x, cur_data] of Object.entries(data)) {
    let canvas = document.createElement('canvas')
    canvas.id = x
    let heading = document.createElement('h2')
    heading.id = `${x}-heading`
    heading.textContent = titles[x]
    heading.classList.add(...h2_classes)
    let headingLink = document.createElement('a')
    headingLink.href = `#${heading.id}`
    headingLink.classList.add('text-muted', 'text-decoration-none', 'ms-2')
    headingLink.setAttribute('aria-label', `Link zu ${titles[x]}`)
    headingLink.title = `Link zu ${titles[x]}`
    let linkIcon = document.createElement('i')
    linkIcon.classList.add('bi', 'bi-link-45deg')
    linkIcon.setAttribute('aria-hidden', 'true')
    headingLink.append(linkIcon)
    heading.append(headingLink)
    let downloadLink = document.createElement('a')
    downloadLink.href = URL.createObjectURL(new Blob([JSON.stringify(cur_data)], { type: 'application/json' }))
    downloadLink.download = `${x}.json`
    downloadLink.title = `${titles[x]} als JSON herunterladen`
    downloadLink.setAttribute('aria-label', `${titles[x]} als JSON herunterladen`)
    downloadLink.classList.add('text-muted', 'ms-2', 'fs-5')
    let downloadIcon = document.createElement('i')
    downloadIcon.classList.add('bi', 'bi-download')
    downloadIcon.setAttribute('aria-hidden', 'true')
    downloadLink.append(downloadIcon)
    heading.append(downloadLink)
    let button = document.createElement('button')
    button.textContent = "Zoom zurücksetzen"
    button.id = `${x}-resetButton`
    button.classList.add(...button_classes)
    container.append(heading)
    container.append(button)
    container.append(canvas)
    const datasets = x === 'authorsPerDecade'
        ? (cur_data as AuthorsPerDecadePayload).data.map((series) => ({
            label: series.label,
            data: series.data,
        }))
        : [
            {
                label: x === 'authorGender' ? 'Personen' : 'Texte',
                data: (cur_data as SimpleChartPayload).data,
            },
        ]
    let cur_chart = new Chart(
        canvas,
        {
            type: 'bar',
            data: {
                labels: cur_data.labels.map(String),
                datasets
            },
            options: {
                plugins: {
                    zoom: {
                        zoom: {
                            wheel: {
                                enabled: true,
                            },
                            pinch: {
                                enabled: true
                            },
                            mode: 'x',
                        }
                    }
                }
            }
        }
    );
    button.addEventListener('click', () => {
        if (cur_chart) {
            cur_chart.resetZoom();
        }
    });
}


