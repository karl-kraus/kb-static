<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema"
    xmlns:tei="http://www.tei-c.org/ns/1.0"
    exclude-result-prefixes="xs tei"
    version="2.0">
    <!-- italic: every hi[@rendition='#italic'], plus attribute-less hi inside comment notes -->
    <xsl:template match="tei:hi[@rendition = '#italic'] | tei:note[@type = 'comment']//tei:hi[not(@*)]">
        <span class="fst-italic">
            <xsl:apply-templates/>
        </span>
    </xsl:template>
</xsl:stylesheet>
