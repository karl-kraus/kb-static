<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
    xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:tei="http://www.tei-c.org/ns/1.0"
    version="2.0" exclude-result-prefixes="xsl tei xs">
    <xsl:template match="tei:bibl" name="bibl_detail">
        <div class="row flex-lg-row">
            <div class="col-lg-6">
                <dl>
                    <dt>Kategorie</dt>
                    <dd>
                        <a href="{'bibliographie.html#'||./tei:num[@type='category']/text()}">
                            <xsl:value-of select="./tei:note[@type='category']/text()"/>
                        </a>
                    </dd>
                    <dt>KAB-Nummer</dt>
                    <dd>
                        <a href="{'bibliographie.html#'||./@xml:id}">
                            <xsl:value-of select="./tei:num[@type='id']/text()"/>
                        </a>
                        
                    </dd>
                    <xsl:if test="./tei:author">
                        <dt>Autor*innen</dt>
                        <xsl:for-each select="./tei:author">
                            <dd>
                                <xsl:choose>
                                    <xsl:when test="@key">
                                        <a href="{replace(@key, '#', '')||'.html'}">
                                            <xsl:value-of select="string-join(.//text())"/>
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="string-join(.//text())"/>
                                    </xsl:otherwise>
                                </xsl:choose>
                                <xsl:if test="@role=('translator', 'translator_monogr')">
                                    <xsl:text> (Übers.)</xsl:text>
                                </xsl:if>
                            </dd>
                        </xsl:for-each>
                    </xsl:if>


                    <xsl:if test="./tei:title[@level='a']">
                        <dt>Titel</dt>
                        <dd>
                            <xsl:value-of select="./tei:title[@level='a'][not(@type='subtitle')]"/>
                            <xsl:if test="./tei:title[@level='a' and @type='subtitle']"><xsl:text>. </xsl:text>
                                <xsl:value-of select="./tei:title[@level='a' and @type='subtitle']"/>
                            </xsl:if>
                        </dd>
                        
                        <dt>Erschienen in</dt>
                        <!-- Zeitschrift (j) und Sammelband/Heft (m) je in einem eigenen dd;
                             Titelzusätze (Untertitel, Band, ...) mit ". " angehängt -->
                        <xsl:if test="./tei:title[@level='j']">
                            <dd>
                                <xsl:value-of select="./tei:title[@level='j'][not(@type)]"/>
                                <xsl:for-each select="./tei:title[@level='j'][@type]">
                                    <xsl:text>. </xsl:text>
                                    <xsl:value-of select="."/>
                                </xsl:for-each>
                            </dd>
                        </xsl:if>
                        <xsl:if test="./tei:title[@level='m']">
                            <dd>
                                <xsl:value-of select="./tei:title[@level='m'][not(@type)]"/>
                                <xsl:for-each select="./tei:title[@level='m'][@type]">
                                    <xsl:text>. </xsl:text>
                                    <xsl:value-of select="."/>
                                </xsl:for-each>
                            </dd>
                        </xsl:if>
                    </xsl:if>

                    <xsl:if test="not(./tei:title[@level='a']) and ./tei:title[@level='m']">
                        <dt>Titel</dt>
                        <dd>
                            <xsl:value-of select="./tei:title[@level='m'][not(@type='subtitle')]"/>
                            <xsl:if test="./tei:title[@level='m' and @type='subtitle']"><xsl:text>. </xsl:text>
                                <xsl:value-of select="./tei:title[@level='m' and @type='subtitle']"/>
                            </xsl:if>
                        </dd>
                    </xsl:if>

                    <xsl:if test="./tei:editor">
                        <dt>Herausgeber*innen</dt>
                        <xsl:for-each select="./tei:editor">
                            <dd>
                                <xsl:choose>
                                    <xsl:when test="@key">
                                        <a href="{replace(@key, '#', '')||'.html'}">
                                            <xsl:value-of select="string-join(.//text())"/>
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="string-join(.//text())"/>
                                    </xsl:otherwise>
                                </xsl:choose>
                            </dd>
                        </xsl:for-each>
                    </xsl:if>


                    <xsl:if test="./tei:num[@type='volume'] or ./tei:num[not(@type)]">
                        <dt>Nummer</dt>
                        <xsl:for-each select="./tei:num[@type='volume' or not(@type)]">
                            <dd>
                                <xsl:value-of select="."/>
                            </dd>
                        </xsl:for-each>

                    </xsl:if>

                    <xsl:if test="./tei:title[@level='s']">
                        <dt>Serientitel</dt>
                        <dd>
                            <xsl:value-of select="./tei:title[@level='s']"/>
                        </dd>
                    </xsl:if>

                    <xsl:if test="./tei:num[@type='series']">
                        <dt>Nummer</dt>
                        <dd>
                            <xsl:value-of select="./tei:num[@type='series']"/>
                        </dd>
                    </xsl:if>


                    <xsl:if test="./tei:date">
                        <dt>Datum</dt>
                        <dd>
                            <xsl:value-of select="./tei:date"/>
                        </dd>
                    </xsl:if>

                    <xsl:if test="./tei:publisher">
                        <dt>Verlag(e)</dt>
                        <xsl:for-each select="./tei:publisher">
                            <dd>
                                <a href="{replace(./@key, '#', '')||'.html'}">
                                    <xsl:value-of select="string-join(.//text())"/>
                                </a>
                            </dd>
                        </xsl:for-each>
                        
                    </xsl:if>

                    <xsl:if test="./tei:pubPlace">
                        <dt>Ort(e)</dt>
                        <xsl:for-each select="./tei:pubPlace">
                            <dd>
                                <xsl:choose>
                                    <xsl:when test="@key">
                                        <a href="{replace(@key, '#', '')||'.html'}">
                                            <xsl:value-of select="string-join(.//text())"/>
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="string-join(.//text())"/>
                                    </xsl:otherwise>
                                </xsl:choose>
                                
                            </dd>
                        </xsl:for-each>
                    </xsl:if>

                    <xsl:if test="./tei:biblScope">
                        <dt>Seiten</dt>
                        <dd>
                            <xsl:value-of select="./tei:biblScope"/>
                        </dd>
                    </xsl:if>
                    
                    <xsl:if test="./tei:idno">
                        <dt>Identifiers</dt>
                        <xsl:for-each select="./tei:idno">
                            <dd>
                                <xsl:choose>
                                    <xsl:when test="starts-with(./text(), 'http')">
                                        <a href="{./text()}">
                                            <xsl:value-of select="."/>
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="."/>
                                    </xsl:otherwise>
                                </xsl:choose>
                            </dd>
                        </xsl:for-each>
                    </xsl:if>
                </dl>
            </div>
            <div class="col-lg-6">
                <dl>
                    <dt>Kommentar</dt>
                    <dd><xsl:apply-templates select="./tei:note[@type='comment']"></xsl:apply-templates></dd>
                    <dt>Quelle</dt>
                    <dd><xsl:for-each select="./tei:note[@type='source']"><xsl:value-of select="."/></xsl:for-each></dd>
                </dl>
            </div>
        </div>
    </xsl:template>

    <xsl:template match="tei:hi[@rendition='#italic']">
        <span class="fst-italic">
            <xsl:apply-templates/>
        </span>
    </xsl:template>

    <xsl:template match="tei:org" name="org_detail">
        <dl>
            <xsl:if test="./tei:orgName">
                <dt>Name</dt>
                <xsl:for-each select="./tei:orgName">
                    <dd>
                        <xsl:value-of select="."/>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="./tei:desc">
                <dt>Beschreibung</dt>
                <dd>
                    <xsl:value-of select="./tei:desc"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="./tei:note">
                <dt>Notiz</dt>
                <dd>
                    <xsl:value-of select="./tei:note"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:listBibl/tei:bibl">
                <dt>Verleger der Werke</dt>
                <xsl:for-each select="./tei:listBibl/tei:bibl[@corresp]">
                    <dd>
                        <a href="{replace(@corresp, '#', '')||'.html'}">
                            <xsl:value-of select="./@n"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
        </dl>
    </xsl:template>

    <xsl:template match="tei:person" name="person_detail">
        <div class="row flex-lg-row">
            <div class="col-lg-6">
                <dl>
                    <xsl:if test="./tei:occupation">
                        <dt>Tätigkeiten</dt>
                        <xsl:for-each select="./tei:occupation">
                            <dd><a href="{./@key}"><xsl:value-of select="."/></a></dd>
                        </xsl:for-each>
                    </xsl:if>
                    <xsl:if test="./tei:birth/tei:date">
                        <dt>geboren</dt>
                        <dd>
                            <xsl:value-of select="./tei:birth/tei:date"/>
                        </dd>
                        <xsl:if test="./tei:birth/tei:settlement">
                            <dd>
                                <a href="{replace(./tei:birth/tei:settlement[1]/@key, '#', '')||'.html'}">
                                    <xsl:value-of select="./tei:birth/tei:settlement[1]/tei:placeName"></xsl:value-of>
                                </a>
                            </dd>
                        </xsl:if>
                    </xsl:if>
                    <xsl:if test="./tei:death/tei:date">
                        <dt>gestorben</dt>
                        <dd>
                            <xsl:value-of select="./tei:death/tei:date"/>
                        </dd>
                        <xsl:if test="./tei:death/tei:settlement">
                            <dd>
                                <a href="{replace(./tei:death/tei:settlement/@key, '#', '')||'.html'}">
                                    <xsl:value-of select="./tei:death/tei:settlement/tei:placeName"></xsl:value-of>
                                </a>
                            </dd>
                        </xsl:if>
                    </xsl:if>
                    <xsl:if test="./tei:idno">
                        <dt>Identifiers</dt>
                        <xsl:for-each select="./tei:idno">
                            <dd>
                                <xsl:choose>
                                    <xsl:when test="starts-with(./text(), 'http')">
                                        <a href="{./text()}">
                                            <xsl:value-of select="."/>
                                        </a>
                                    </xsl:when>
                                    <xsl:otherwise>
                                        <xsl:value-of select="."/>
                                    </xsl:otherwise>
                                </xsl:choose>
                            </dd>
                        </xsl:for-each>
                    </xsl:if>
                    <xsl:if test="./tei:listBibl/tei:bibl">
                        <dt>Autor*in von Werken</dt>
                        <xsl:for-each select="./tei:listBibl/tei:bibl[@corresp]">
                            <dd>
                                <a href="{replace(@corresp, '#', '')||'.html'}">
                                <xsl:value-of select="./@n"/>
                            </a>
                            </dd>
                        </xsl:for-each>
                    </xsl:if>
                </dl>
            </div>
            <div class="col-lg-6">
                <xsl:choose>
                    <xsl:when test="./tei:figure">
                        <figure class="figure">
                            <img src="{./tei:figure/tei:graphic/@url}"
                                class="d-block mx-lg-auto img-fluid"
                                alt="{'Porträt '||@n}" width="400" height="600"
                                loading="lazy"/>
                            <figcaption class="pt-3 figure-caption"><xsl:value-of select="./tei:figure/tei:ab[@type='publisher']"/></figcaption>
                        </figure>
                    </xsl:when>
                    <xsl:otherwise>
                        <img src="vendor/bootstrap-icons/icons/person-square.svg"
                            class="d-block mx-lg-auto img-fluid"
                            alt="Kein Bild vorhanden" width="200"/>
                    </xsl:otherwise>
                </xsl:choose>
            </div>
        </div>
    </xsl:template>
    
    <xsl:template match="tei:place" name="place_detail">
        <dl>
            <dt>Ortsname</dt>
            <dd>
                <xsl:choose>
                    <xsl:when test="./tei:settlement/tei:placeName">
                        <xsl:value-of select="./tei:settlement/tei:placeName"/>
                    </xsl:when>
                    <xsl:otherwise>
                        <xsl:value-of select="./tei:placeName"/>
                    </xsl:otherwise>
                </xsl:choose>
            </dd>
            <xsl:if test="./tei:location[@type = 'located_in_place']">
                <dt>Teil von</dt>
                <xsl:for-each select="./tei:location[@type = 'located_in_place']">
                    <dd>
                        <a href="{./tei:placeName/@key}.html">
                            <xsl:value-of select="./tei:placeName"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test="./tei:country">
                <dt>Land</dt>
                <dd>
                    <xsl:value-of select="./tei:country"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:settlement">
                <dt>Ortstyp</dt>
                <dd>
                    <xsl:value-of select="./tei:settlement/@type"/>, <xsl:value-of
                        select="./tei:desc[@type = 'entity_type']"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:idno">
                <dt>Identifiers</dt>
                <xsl:for-each select="./tei:idno">
                    <dd>
                        <xsl:choose>
                            <xsl:when test="starts-with(./text(), 'http')">
                                <a href="{./text()}">
                                    <xsl:value-of select="."/>
                                </a>
                            </xsl:when>
                            <xsl:otherwise>
                                <xsl:value-of select="."/>
                            </xsl:otherwise>
                        </xsl:choose>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            <xsl:if test=".//tei:location">
                <dt>Breitengrad</dt>
                <dd>
                    <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[1]"/>
                </dd>
            </xsl:if>
            <xsl:if test=".//tei:location">
                
                <dt>Längengrad</dt>
                <dd>
                    <xsl:value-of select="tokenize(./tei:location[1]/tei:geo[1], '\s')[2]"/>
                </dd>
            </xsl:if>
            <xsl:if test="./tei:listBibl/tei:bibl">
                <dt>Erscheinungsort von</dt>
                <xsl:for-each select="./tei:listBibl/tei:bibl[@corresp]">
                    <dd>
                        <a href="{replace(@corresp, '#', '')||'.html'}">
                            <xsl:value-of select="./@n"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            
            <xsl:if test=".//tei:listPerson[@type='born_in']">
                <dt>Geburtsort von</dt>
                <xsl:for-each select=".//tei:listPerson[@type='born_in']/tei:person">
                    <dd>
                        <a href="{replace(@corresp, '#', '')||'.html'}">
                            <xsl:value-of select="./tei:persName"/>
                        </a>
                    </dd>
                </xsl:for-each>
            </xsl:if>
            
            <xsl:if test=".//tei:listPerson[@type='died_in']">
                <dt>Sterbeort von</dt>
                <xsl:for-each select=".//tei:listPerson[@type='died_in']/tei:person">
                    <dd>
                        <a href="{replace(@corresp, '#', '')||'.html'}">
                            <xsl:value-of select="./tei:persName"/>
                        </a>
                    </dd>
                </xsl:for-each>
                
            </xsl:if>
        </dl>
    </xsl:template>
</xsl:stylesheet>
